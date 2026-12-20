// M575 Toggle • macOS vector icon. Coordinates in a 1024 pt design square.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <ImageIO/ImageIO.h>
#include <math.h>

static CGContextRef g;
static CGColorSpaceRef space;
static CGColorRef color(uint32_t c) {
    CGFloat rgba[]={(c>>24)/255.,((c>>16)&255)/255.,((c>>8)&255)/255.,(c&255)/255.};
    return CGColorCreate(space,rgba);
}
static void blend(CGPoint p,CGPoint q,CGFloat radius,CGFloat *stops,uint32_t *rgba,int n) {
    NSMutableArray *a=[NSMutableArray array];
    for(int i=0;i<n;i++) [a addObject:CFBridgingRelease(color(rgba[i]))];
    CGGradientRef d=CGGradientCreateWithColors(space,(__bridge CFArrayRef)a,stops);
    if(radius>0) CGContextDrawRadialGradient(g,d,p,0,q,radius,3);
    else CGContextDrawLinearGradient(g,d,p,q,3);
    CGGradientRelease(d);
}
#define P(x,y) CGPointMake((x),(y))
#define M(x,y) CGContextMoveToPoint(g,x,y)
#define L(x,y) CGContextAddLineToPoint(g,x,y)
#define B(a,b,c,d,e,f) CGContextAddCurveToPoint(g,a,b,c,d,e,f)
#define Z() CGContextClosePath(g)
#define SAVE() CGContextSaveGState(g)
#define END() CGContextRestoreGState(g)
#define CLIP() CGContextClip(g)
static void wash(CGFloat x,CGFloat y,CGFloat w,CGFloat h,uint32_t rgba) {
    SAVE(); CGContextTranslateCTM(g,x,y); CGContextScaleCTM(g,w,h);
    blend(P(0,0),P(0,0),1,(CGFloat[]){0,.46,1},(uint32_t[]){rgba,(rgba&0xffffff00)|(int)((rgba&255)*.42),rgba&0xffffff00},3);
    END();
}
static void fill(uint32_t rgba){
    CGColorRef c=color(rgba);CGContextSetFillColorWithColor(g,c);CGContextFillPath(g);CGColorRelease(c);
}
static void stroke(CGFloat w,uint32_t rgba){
    CGColorRef c=color(rgba);CGContextSetStrokeColorWithColor(g,c);CGContextSetLineWidth(g,w);CGContextStrokePath(g);CGColorRelease(c);
}
static void dropShadow(CGFloat r,CGFloat y,uint32_t rgba){
    CGColorRef c=color(rgba);CGFloat k=fabs(CGContextGetCTM(g).a);
    CGContextSetShadowWithColor(g,CGSizeMake(0,-y*k),r*k,c);CGColorRelease(c);
}
static void tile(void){
    M(512,100);L(664,100);
    B(755,100,802,108,846,143);B(902,185,924,238,924,360);
    L(924,664);
    B(924,786,902,839,846,881);B(802,916,755,924,664,924);
    L(360,924);
    B(269,924,222,916,178,881);B(122,839,100,786,100,664);
    L(100,360);
    B(100,238,122,185,178,143);B(222,108,269,100,360,100);Z();
}
static void background(void) {
    SAVE();dropShadow(30,16,0x030b1f5c);tile();fill(0x09152cff);END();
    SAVE();tile();CLIP();
    blend(P(406,99),P(633,940),0,(CGFloat[]){0,.34,.7,1},(uint32_t[]){0x18395bff,0x102744ff,0x09132bff,0x102141ff},4);
    wash(130,95,632,514,0x6ca0b747);
    wash(820,925,468,503,0x1776904d);
    wash(482,444,346,355,0x0adad769);
    wash(514,735,330,116,0x000313db);
    tile();stroke(14,0x0e1e3518);
    tile();stroke(5,0xb5edff60);
    END();
}
static void orb(void){
    CGRect circle=CGRectMake(-213,-213,426,426);
    SAVE();
    dropShadow(40,28,0x000814b5); CGContextAddEllipseInRect(g,circle);fill(0x0c485dff);
    END();SAVE();
    CGContextAddEllipseInRect(g,circle);CLIP();
    blend(P(-107,-139),P(-45,-41),273,(CGFloat[]){0,.29,.48,.68,.84,.94,1},
          (uint32_t[]){0xccfff6ff,0x69fae4ff,0x1ce2caff,0x02b5aeff,0x007677ff,0x005369ff,0x068388ff},7);
    wash(145,-80,190,220,0x5effee89);
    wash(-209,72,169,210,0x30a5ffc0);
    wash(-37,211,220,110,0x23fffeb8);
    wash(165,124,164,148,0x18f4ce83);
    SAVE();
    M(-218,-68);B(-91,-208,56,-172,170,-124);B(117,-249,-106,-245,-218,-136);Z();CLIP();
    blend(P(-100,-220),P(-45,-115),0,(CGFloat[]){0,1},(uint32_t[]){0xe0ffffa5,0xeeffff00},2);
    END();
    SAVE();
    M(-171,-66);B(-166,-133,-75,-194,-20,-177);B(6,-169,-25,-145,-60,-128);B(-117,-97,-170,-14,-171,-66);Z();CLIP();
    blend(P(-110,-174),P(-68,-94),0,(CGFloat[]){0,.54,1},(uint32_t[]){0xfffffff3,0xffffff90,0xffffff07},3);END();
    wash(-116,-137,36,24,0xffffffe1);
    SAVE();
    M(-117,173); B(25,221,161,137,199,30);B(204,127,82,257,-117,173);Z();CLIP();
    blend(P(112,192),P(85,128),0,(CGFloat[]){0,.75,1},(uint32_t[]){0x97fff9bb,0x37fff430,0x37fff400},3);
    END();
    CGContextAddEllipseInRect(g,circle);stroke(8,0xaaeffa30);
    CGContextAddEllipseInRect(g,circle);stroke(3.5,0xdcffff82);
    END();
}
static void arrow(void) {
    M(-325,-31);
    B(-301,-169,-192,-295,-9,-295);
    B(114,-295,216,-238,282,-173);
    L(314,-212);
    B(320,-220,331,-217,332,-206);
    L(352,-41);
    B(353,-30,344,-24,335,-28);
    L(177,-78);
    B(166,-82,165,-92,172,-100);
    L(212,-128);
    B(170,-179,82,-232,-8,-232);
    B(-146,-232,-267,-155,-325,-31);
    Z();
}
static void mark(void){
    background();
    CGContextTranslateCTM(g,512,512); orb();
    CGContextRotateCTM(g,-.48);
    for(int i=0;i<2;i++){
        SAVE();dropShadow(14,8,0x00062260);arrow();fill(0xe3f8ffff);END();
        SAVE();arrow();CLIP();
        blend(P(-200,-160),P(320,-160),0,(CGFloat[]){0,.45,.77,1},
              (uint32_t[]){0x84b8d4ff,0xd4f4ffff,0xffffffff,0xf3ffffff},4);
        arrow();stroke(4,0xffffff99);END();
        CGContextRotateCTM(g,M_PI);
    }
}
static CGContextRef canvas(size_t n){
    return CGBitmapContextCreate(NULL,n,n,8,4*n,space,kCGImageAlphaPremultipliedLast);
}
static void writeSize(CGImageRef source,size_t n,NSString *filename){
    CGContextRef render=canvas(n);
    CGContextSetInterpolationQuality(render,kCGInterpolationHigh);
    CGContextDrawImage(render,CGRectMake(0,0,n,n),source);
    CGImageRef result=CGBitmapContextCreateImage(render);
    NSURL *url=[NSURL fileURLWithPath:filename];
    CGImageDestinationRef dest=CGImageDestinationCreateWithURL((__bridge CFURLRef)url,CFSTR("public.png"),1,NULL);
    CGImageDestinationAddImage(dest,result,NULL);
    if(!CGImageDestinationFinalize(dest)) exit(2);
    CFRelease(dest);CGImageRelease(result);CGContextRelease(render);
}
int main(int argc,char **argv){@autoreleasepool{
    if(argc!=2) return 1;
    NSString *directory=[NSString stringWithUTF8String:argv[1]];
    space=CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    const size_t n=2048;g=canvas(n);
    CGContextTranslateCTM(g,0,n);CGContextScaleCTM(g,n/1024.,-(CGFloat)n/1024.);mark();
    CGImageRef source=CGBitmapContextCreateImage(g);
    for(NSNumber *points in @[@16,@32,@128,@256,@512]){
        for(int scale=1;scale<=2;scale++){
            NSString *path=[NSString stringWithFormat:@"%@/icon_%@x%@%@.png",directory,points,points,scale==2?@"@2x":@""];
            writeSize(source,points.intValue*scale,path);
        }
    }
    CGImageRelease(source);CGContextRelease(g);CGColorSpaceRelease(space);return 0;
}}
