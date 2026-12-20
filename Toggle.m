// Local momentary DPI toggle for Logitech ERGO 575B over Bluetooth LE.
// Use a shared, non-exclusive HID++ connection. No event tap or key mapping.
#import "Toggle.h"
#import <IOKit/IOKitLib.h>
#import <IOKit/hid/IOHIDManager.h>
#include <sys/file.h>
#include <unistd.h>
#include <time.h>

enum { kVendor = 0x046d, kProduct = 0xb02f, kDefaultA = 150, kDefaultB = 800, kClient = 0x0d };
typedef struct {
    uint8_t feature, function, payload[16];
    int status;
} Pending;
static uint64_t nowMs(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW)/1000000; }
static void reply(void *ctx, IOReturn result, void *sender, IOHIDReportType type,
                  uint32_t reportID, uint8_t *report, CFIndex size) {
    Pending *p = ctx;
    if (result || reportID != 0x11 || size != 20 || report[0] != 0x11 || report[1] != 0xff) return;
    if (report[2] == 0xff && report[3] == p->feature && report[4] == p->function) {
        p->status = -1; return;
    }
    if (report[2] == p->feature && report[3] == p->function) {
        memcpy(p->payload, report + 4, sizeof p->payload);
        p->status = 1;
    }
}
static BOOL query(IOHIDDeviceRef dev, Pending *p, uint8_t feature, int fn, int a, int b, int c) {
    const uint8_t command = (fn << 4) | kClient;
    uint8_t out[20] = {0x11,0xff,feature,command,a,b,c};
    for (int i = 0; i < 2; i++) {
        *p = (Pending){ .feature = feature, .function = command };
        IOReturn status = IOHIDDeviceSetReport(dev,kIOHIDReportTypeOutput,0x11,out,20);
        if (status) return NO;
        uint64_t end = nowMs() + 420;
        while (!p->status && nowMs() < end)
            CFRunLoopRunInMode(kCFRunLoopDefaultMode,0.015,true);
        if (p->status) return p->status == 1;
    }
    return NO;
}
static int readDPI(IOHIDDeviceRef dev, Pending *p, uint8_t f) {
    if (!query(dev,p,f,2,0,0,0) || p->payload[0]) return -1;
    int dpi = ((int)p->payload[1] << 8) | p->payload[2];
    return dpi >= 100 && dpi <= 2000 ? dpi : -1;
}
static BOOL valid(int v) { return v>=100 && v<=2000 && v%50==0; }
typedef struct { int a,b; } Pair;
static BOOL validPair(Pair pair) {return valid(pair.a) && valid(pair.b) && pair.a!=pair.b;}
typedef enum { Toggle, Read, Preview, Restore, Save } Mode;
typedef struct {
    Mode mode;
    Pair pair, requested;
    int before,after,target,expected;
    BOOL ok,saved;
    uint64_t writeAck;
} Operation;
typedef struct {
    uint64_t entryID;
    uint8_t index;
} DPIFeature;
static NSString *operate(Operation *o) {
    // Serialized by device.lock. Reuse only the feature index, never the DPI
    // or an open HID handle. Any failure leaves the next request uncached.
    static DPIFeature cached;
    DPIFeature previous = cached;
    cached = (DPIFeature){0};
    IOHIDManagerRef manager = IOHIDManagerCreate(kCFAllocatorDefault,0);
    if (!manager) return @"error.hid";
    IOHIDManagerSetDeviceMatching(manager, (__bridge CFDictionaryRef)
                                 @{@"VendorID":@(kVendor),@"ProductID":@(kProduct)});
    NSSet *devices = CFBridgingRelease(IOHIDManagerCopyDevices(manager));
    CFRelease(manager);
    if (devices.count != 1) return devices.count ? @"error.multiple" : @"error.connect";
    __attribute__((objc_precise_lifetime)) id device = devices.anyObject;
    IOHIDDeviceRef dev = (__bridge IOHIDDeviceRef)device;
    IOReturn ret = IOHIDDeviceOpen(dev,0);
    if (ret == kIOReturnNotPermitted) return @"error.permission";
    if (ret) return @"error.open";
    uint64_t entryID = 0;
    io_service_t service = IOHIDDeviceGetService(dev);
    if (service && IORegistryEntryGetRegistryEntryID(service,&entryID) != KERN_SUCCESS) entryID = 0;
    uint8_t f = entryID && entryID == previous.entryID ? previous.index : 0;
    uint8_t input[64] = {0};
    Pending p = {0};
    IOHIDDeviceRegisterInputReportCallback(dev,input,sizeof input,reply,&p);
    IOHIDDeviceScheduleWithRunLoop(dev,CFRunLoopGetCurrent(),kCFRunLoopDefaultMode);
    NSString *result = @"error.feature";
    do {
        // A fresh read is mandatory, even on a cache hit. Rediscover 0x2201
        // on a new connection or if the cached index no longer answers.
        int before = f ? readDPI(dev,&p,f) : -1;
        if (before < 0) {
            if (!query(dev,&p,0,0,0x22,0x01,0) || !p.payload[0]) break;
            f = p.payload[0];
            before = readDPI(dev,&p,f);
            if (before < 0) { result = @"error.read"; break; }
        }
        o->before = o->after = before;
        int next = before;
        switch (o->mode) {
            case Read: break;
            case Restore:
                // Don't undo a subsequent press of the physical button.
                if (before==o->expected) next=o->target;
                break;
            case Preview: next=o->target; break;
            case Toggle: next=(before==o->pair.a ? o->pair.b : o->pair.a); break;
            case Save:
                // Keep the active slot, including an explicitly previewed slot.
                if (before==o->expected && (o->target==1 || o->target==2))
                    next=o->target==1 ? o->requested.a : o->requested.b;
                else if (before==o->pair.b) next=o->requested.b;
                else if (before==o->pair.a) next=o->requested.a;
                else if (before!=o->requested.b) next=o->requested.a;
                break;
        }
        if (next==before) {
            o->ok=YES;
            result = [NSString stringWithFormat:@"M575  %d DPI",before]; break;
        }
        int actual = -1;
        // A retry always writes the same target. Never invert twice on a timeout.
        for (int i=0;i<2;i++) {
            if (query(dev,&p,f,3,0,next >> 8,next & 255) && !o->writeAck)
                o->writeAck = nowMs();
            actual = readDPI(dev,&p,f);
            if (actual == next) break;
            if (i == 0) usleep(30000);
        }
        o->ok = actual == next;
        o->after=actual;
        result = o->ok ? [NSString stringWithFormat:@"%d → %d DPI OK",before,actual] : @"error.write";
    } while (0);
    IOHIDDeviceUnscheduleFromRunLoop(dev,CFRunLoopGetCurrent(),kCFRunLoopDefaultMode);
    IOHIDDeviceClose(dev,0);
    if (o->ok && entryID) cached = (DPIFeature){entryID,f};
    return result;
}
static NSData *resultData(Operation o, NSString *message) {
    NSDictionary *r=@{@"ok":@(o.ok),@"saved":@(o.saved),@"message":message,
                      @"a":@(o.pair.a),@"b":@(o.pair.b),@"before":@(o.before),@"dpi":@(o.after)};
    return [NSJSONSerialization dataWithJSONObject:r options:0 error:nil];
}
static int number(const char *s) {
    char *end;
    long n=strtol(s,&end,10);
    return (*s && !*end && n>=0 && n<=2000) ? (int)n : -1;
}
static BOOL parse(Operation *o, int argc, const char **argv) {
    if (argc==2 && !strcmp(argv[1],"--toggle")) {o->mode=Toggle;return YES;}
    if (argc==2 && (!strcmp(argv[1],"--read") || !strcmp(argv[1],"--status"))) {
        o->mode=Read;return YES;
    }
    if (argc==3 && !strcmp(argv[1],"--preview")) {
        o->mode=Preview; o->target=number(argv[2]);return valid(o->target);
    }
    if (argc==4 && !strcmp(argv[1],"--restore")) {
        o->mode=Restore; o->target=number(argv[2]); o->expected=number(argv[3]);
        return valid(o->target) && valid(o->expected);
    }
    if (argc==6 && !strcmp(argv[1],"--save")) {
        o->mode=Save; o->requested=(Pair){number(argv[2]),number(argv[3])};
        o->target=number(argv[4]); o->expected=number(argv[5]);
        return validPair(o->requested) && o->target>=0 && o->target<=2 &&
               (o->target==0 || valid(o->expected));
    }
    return NO;
}
NSData *M575Command(NSArray<NSString *> *arguments) {
    Operation o={.pair={kDefaultA,kDefaultB}};
    const char *argv[6]={"M575 Toggle"};
    if (arguments.count>5) return resultData(o,@"error.input");
    for (NSUInteger i=0;i<arguments.count;i++) argv[i+1]=arguments[i].UTF8String;
    if (!parse(&o,(int)arguments.count+1,argv)) return resultData(o,@"error.input");
    NSFileManager *fm=[NSFileManager defaultManager];
    NSURL *folder=[[[fm URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask]
                    firstObject] URLByAppendingPathComponent:@"M575 Toggle" isDirectory:YES];
    if (![fm createDirectoryAtURL:folder withIntermediateDirectories:YES attributes:@{NSFilePosixPermissions:@0700} error:nil]) {
        return resultData(o,@"error.settings");
    }
    NSURL *prefs=[folder URLByAppendingPathComponent:@"speeds.json"];
    NSURL *guard=[folder URLByAppendingPathComponent:@"device.lock"];
    int fd=open(guard.fileSystemRepresentation,O_RDWR|O_CREAT|O_NOFOLLOW|O_CLOEXEC,0600);
    if (fd<0 || flock(fd,LOCK_EX)<0) { if(fd>=0) close(fd); return resultData(o,@"error.settings"); }
    NSData *data=[NSData dataWithContentsOfURL:prefs];
    if (data) {
        id d=[NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        if ([d isKindOfClass:NSDictionary.class] && [d[@"a"] isKindOfClass:NSNumber.class] &&
            [d[@"b"] isKindOfClass:NSNumber.class]) {
            Pair stored={[d[@"a"] intValue],[d[@"b"] intValue]};
            if (validPair(stored)) o.pair=stored;
        }
    }
    uint64_t start=nowMs();
    if (o.mode==Save) {
        NSData *encoded=[NSJSONSerialization dataWithJSONObject:@{@"a":@(o.requested.a),@"b":@(o.requested.b)}
                                                      options:0 error:nil];
        if (![encoded writeToURL:prefs options:NSDataWritingAtomic error:nil]) {
            close(fd); return resultData(o,@"error.save");
        }
        o.saved=YES;
    }
    NSString *res=operate(&o);
    if (o.saved) o.pair=o.requested;
    if (o.mode==Toggle) {
        uint64_t total = nowMs()-start;
        NSString *ack = o.writeAck ? [NSString stringWithFormat:@"%llu ms",(unsigned long long)(o.writeAck-start)] : @"n/a";
        NSString *line=[NSString stringWithFormat:@"%@  %@  write_ack=%@  (%llu ms)\n",
                        [NSDate date],res,ack,(unsigned long long)total];
        NSString *path=[NSHomeDirectory() stringByAppendingPathComponent:@"Library/Logs/M575Toggle.log"];
        int logfd=open(path.fileSystemRepresentation,O_RDWR|O_CREAT|O_NOFOLLOW|O_CLOEXEC,0600);
        if (logfd>=0) {
            if (lseek(logfd,0,SEEK_END)>16384) { ftruncate(logfd,0); lseek(logfd,0,SEEK_SET); }
            write(logfd,line.UTF8String,strlen(line.UTF8String));close(logfd);
        }
    }
    close(fd);
    return resultData(o,res);
}
