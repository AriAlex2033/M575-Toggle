import AppKit
import SwiftUI

struct Reply: Decodable {
    var ok, saved: Bool
    var message: String
    var a, b, before, dpi: Int
}

enum Device {
    static let queue = DispatchQueue(label: "local.ari.M575Toggle.hid", qos: .userInteractive)
    static func run(_ args: [String]) -> Reply? {
        try? JSONDecoder().decode(Reply.self, from: M575Command(args))
    }
    static func valid(_ dpi: Int) -> Bool { Scale.valid(dpi) }
}

final class SettingsModel: NSObject, ObservableObject {
    @Published var values = ["150","800"]
    @Published var saved = [150,800]
    @Published var dpi = 0
    @Published var busy = false
    @Published var warning = ""
    @Published var success = ""
    @Published var testSlot: Int?
    private var original = 0, trial = 0
    private var loaded = false
    private var closing: (() -> Void)?
    private var updated = Date.distantPast
    var numbers: [Int] { values.map { Int($0) ?? 0 } }
    var valid: Bool { numbers.allSatisfy(Device.valid) && numbers[0] != numbers[1] }
    var changed: Bool { numbers != saved }
    @Published var map = ButtonMap()
    @Published var manual = UserDefaults.standard.string(forKey: "M575DiagramButton").flatMap(MouseKey.init(rawValue:)) {
        didSet { UserDefaults.standard.set(manual?.rawValue, forKey: "M575DiagramButton") }
    }
    var diagram: Diagram { Diagram(map: map, manual: manual) }
    @Published var language: Language {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "M575Language")
            updateStrings()
        }
    }
    @Published private(set) var strings: Strings
    var languageDidChange: (() -> Void)?
    func t(_ key: String) -> String { strings[key] }
    var connection: String {
        if dpi > 0 { return "connected" }
        if busy { return "connecting" }
        return warning == "error.permission" ? "permission" : "offline"
    }
    var notice: String {
        if !numbers.allSatisfy(Device.valid) { return "invalidRange" }
        if !valid { return "identical" }
        if !warning.isEmpty { return warning }
        if !success.isEmpty { return success }
        if testSlot != nil { return "preview" }
        return "range"
    }
    override init() {
        let choice = UserDefaults.standard.string(forKey: "M575Language").flatMap(Language.init(rawValue:)) ?? .system
        language = choice
        strings = Strings(choice)
        super.init()
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(updateStrings), name: NSLocale.currentLocaleDidChangeNotification, object: nil)
    }
    @objc private func updateStrings() {
        guard strings.language != language.resolved() else { return }
        strings = Strings(language)
        languageDidChange?()
    }
    private let mappingQueue = DispatchQueue(label: "local.ari.M575Toggle.diagram", qos: .userInitiated)
    func updateMap() {
        mappingQueue.async {
            let newMap = ButtonMap.read()
            DispatchQueue.main.async {
                if self.map != newMap { self.map = newMap }
            }
        }
    }
    func activated() {
        updateStrings()
        // Panel.onAppear performs the initial read for each settings window.
        guard loaded else { return }
        updateMap()
        if !busy && Date().timeIntervalSince(updated) > 1 { request(["--status"]) }
    }
    func buttonPressed(_ result: Reply?) {
        success = ""
        if let r = result, r.ok {
            cancelTrial()
            dpi = r.dpi
            warning = ""
            updated = Date()
        } else {
            dpi = 0
            warning = result?.message ?? "error.read"
        }
    }
    func previewOther() {
        guard valid else { return }
        preview(numbers[0] == dpi ? 1 : 0)
    }
    func edit(_ i: Int, _ text: String) {
        values[i] = text.compactMap { digit in
            digit.wholeNumberValue.flatMap { (0...9).contains($0) ? String($0) : nil }
        }.prefix(6).joined()
        success = ""
    }
    func setDefaults() {
        values = ["150","800"]
        success = changed ? "resetHint" : ""
    }
    func cancelTrial() { original = 0; trial = 0; testSlot = nil }
    func refresh() {
        updateMap()
        request(["--status"])
    }
    func preview(_ i: Int) {
        guard Device.valid(numbers[i]) else { return }
        request(["--preview",String(numbers[i])], index:i)
    }
    func save() {
        guard valid else { return }
        request(["--save",String(numbers[0]),String(numbers[1]),String((testSlot ?? -1) + 1),String(trial)])
    }
    func readyToClose(retry: @escaping () -> Void) -> Bool {
        if busy { closing = retry; return false }
        if trial > 0 && original > 0 && original != trial {
            let args = ["--restore", String(original),String(trial)]
            cancelTrial()
            closing = retry
            request(args)
            return false
        }
        return true
    }
    private func request(_ args: [String], index: Int? = nil) {
        guard !busy else { return }
        busy = true
        Device.queue.async {
            let result = Device.run(args)
            DispatchQueue.main.async {
                self.busy = false
                self.updated = Date()
                if let r = result {
                    self.warning = r.ok ? "" : (r.saved ? "savedOffline" : r.message)
                    self.success = ""
                    self.dpi = max(0,r.dpi)
                    if !self.loaded || r.saved {
                        self.loaded = true
                        self.saved = [r.a,r.b]
                        self.values = [String(r.a),String(r.b)]
                    }
                    if r.saved {
                        self.cancelTrial()
                        if r.ok { self.success = "saved" }
                    } else if r.ok, let index = index {
                        if self.trial != r.before { self.original = r.before }
                        self.testSlot = index
                        self.trial = r.dpi
                    } else if r.ok && r.dpi != self.trial {
                        self.cancelTrial()
                    }
                } else { self.warning = "error.read" }
                if let callback = self.closing {
                    self.closing = nil
                    callback()
                }
            }
        }
    }
}

final class Delegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var model: SettingsModel?
    private var window: NSWindow?
    private var reopenAfterClose = false
    private var receivedAction = false
    private var pendingActions = 0
    private var terminating = false
    private var ready = false

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        receivedAction = true
        let action = ActionFile.url?.resolvingSymlinksInPath()
        guard !terminating, let action, filenames.count == 1, URL(fileURLWithPath:filenames[0]).resolvingSymlinksInPath() == action else {
            sender.reply(toOpenOrPrint:.failure)
            if !ready && pendingActions == 0 { sender.terminate(nil) }
            return
        }
        pendingActions += 1
        sender.reply(toOpenOrPrint:.success)
        Device.queue.async {
            let result = Device.run(["--toggle"])
            DispatchQueue.main.async {
                self.pendingActions -= 1
                self.model?.buttonPressed(result)
                self.finishClosing()
            }
        }
    }
    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool { false }
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }
    func applicationDidBecomeActive(_ notification: Notification) {
        guard window != nil, pendingActions == 0 else { return }
        model?.activated()
    }
    func applicationShouldHandleReopen(_ sender:NSApplication, hasVisibleWindows:Bool) -> Bool {
        if ready { showSettings() }
        return false
    }
    func applicationDidFinishLaunching(_ note: Notification) {
        ready = true
        if !receivedAction { showSettings() }
    }
    private func updateMenu() {
        guard let model else { return }
        let menu = NSMenu(), root = NSMenuItem(), edit = NSMenuItem()
        menu.addItem(root)
        menu.addItem(edit)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: model.t("closeWindow"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        appMenu.addItem(withTitle: model.t("quit"), action: #selector(NSApp.terminate(_:)), keyEquivalent: "q")
        root.submenu = appMenu
        let editMenu = NSMenu(title: model.t("edit"))
        for (label, key) in [("cut","x"), ("copy","c"), ("paste","v"), ("selectAll","a")] {
            editMenu.addItem(withTitle: model.t(label), action: Selector(label + ":"), keyEquivalent: key)
        }
        edit.submenu = editMenu
        NSApp.mainMenu = menu
    }
    private func showSettings() {
        guard !terminating else { return }
        if let window {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps:true)
            return
        }
        // Wait for an earlier preview to be restored before reading current DPI.
        guard model == nil else { reopenAfterClose = true; return }
        NSApp.setActivationPolicy(.regular)
        let model = SettingsModel()
        self.model = model
        model.languageDidChange = { [weak self] in self?.updateMenu() }
        updateMenu()
        let hosting=NSHostingView(rootView:Panel(model:model))
        hosting.sizingOptions = []
        let window=NSWindow(contentRect:NSRect(origin:.zero,size:Panel.size),
                        styleMask:[.titled,.closable,.miniaturizable,.fullSizeContentView],
                        backing:.buffered,defer:false)
        self.window=window
        window.appearance=NSAppearance(named:.darkAqua)
        window.backgroundColor=NSColor(white:0.1,alpha:1)
        window.title="M575 Toggle"
        window.titlebarAppearsTransparent=true
        window.titleVisibility = .hidden
        window.isMovableByWindowBackground=true
        window.isReleasedWhenClosed=false
        window.contentView=hosting
        window.delegate=self
        window.setFrame(NSRect(origin:.zero,size:Panel.size),display:false)
        window.center()
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(nil)
        NSApp.activate(ignoringOtherApps:true)
    }
    func windowWillClose(_ notification: Notification) {
        window = nil
        model?.languageDidChange = nil
        NSApp.mainMenu = nil
        NSApp.setActivationPolicy(.accessory)
        finishClosing()
    }
    private func finishClosing() {
        // A real button press takes precedence over undoing a preview. Recheck
        // pending actions after every in-flight operation, including a save.
        guard window == nil, pendingActions == 0 else { return }
        if let model, !model.readyToClose(retry: { [weak self] in self?.finishClosing() }) { return }
        model = nil
        if terminating {
            DispatchQueue.main.async { NSApp.reply(toApplicationShouldTerminate:true) }
        } else if reopenAfterClose {
            reopenAfterClose = false
            showSettings()
        }
    }
    func applicationShouldTerminate(_ sender:NSApplication)->NSApplication.TerminateReply {
        if terminating { return .terminateLater }
        guard model != nil || pendingActions > 0 else { return .terminateNow }
        terminating = true
        window?.close()
        return .terminateLater
    }
}

@main struct AppMain {
    static func main() {
        if CommandLine.arguments.count == 2 && ["--read","--status","--toggle"].contains(CommandLine.arguments[1]) {
            let data = M575Command([CommandLine.arguments[1]])
            FileHandle.standardOutput.write(data)
            exit((try? JSONDecoder().decode(Reply.self,from:data))?.ok == true ? 0 : 1)
        }
        let app=NSApplication.shared
        let delegate=Delegate()
        app.delegate=delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }
}
