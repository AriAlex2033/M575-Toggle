// SPDX-License-Identifier: GPL-3.0-only
import AppKit
import ApplicationServices

// This is a one-shot, user-initiated operation. Never edit the Options+ database.
final class OptionsBinding: ObservableObject {
    static let shared = OptionsBinding()
    static let identifier = "com.logi.optionsplus"
    @Published private(set) var working = false
    @Published var message = ""
    @Published var detail = ""
    @Published var lastKey: MouseKey?

    func start(_ key: MouseKey, model: SettingsModel) {
        guard !working else { return }
        lastKey = key
        detail = ""
        guard let file = ActionFile.url else { message = "actionMissing"; return }
        guard let options = NSWorkspace.shared.urlForApplication(withBundleIdentifier: Self.identifier)
            else { message = "optionsMissing"; return }
        guard AXIsProcessTrusted() else { message = "bindPermission"; return }
        guard model.dpi > 0 else { message = "bindUnavailable"; return }
        let displayed = model.map
        working = true
        message = "bindProgress"
        let config = NSWorkspace.OpenConfiguration()
        config.activates = true
        NSWorkspace.shared.openApplication(at: options, configuration: config) { app, _ in
            guard let app, app.bundleIdentifier == Self.identifier, app.bundleURL?.standardizedFileURL == options.standardizedFileURL
                else { self.finish("optionsMissing", model); return }
            DispatchQueue.global(qos: .userInitiated).async {
                let driver = OptionsDriver(app: app, key: key)
                let result = driver.assign(file, displayed:displayed)
                DispatchQueue.main.async {
                    if result == "bindSuccess" { model.manual = nil }
                    self.detail = result == "bindSuccess" ? "" : "  (" + driver.stage + ")"
                    if app.isActive { NSApp.activate(ignoringOtherApps: true) }
                    DispatchQueue.main.asyncAfter(deadline:.now()+0.18) { self.finish(result, model) }
                }
            }
        }
    }

    private func finish(_ result: String, _ model: SettingsModel) {
        message = result
        working = false
        model.updateMap()
    }

    func accessibility() {
        if !AXIsProcessTrusted() {
            let prompt = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
            _ = AXIsProcessTrustedWithOptions([prompt: true] as CFDictionary)
        }
        if let url = URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }
}

private struct ActionWords {
    var global = "Global settings", open = "Open file", edit = "Edit", browse = "Browse file"
    var ok = "OK", all = "All actions", path = "Enter file path", back = "BACK arrow"
    static let locales: [ActionWords] = {
        var list = [ActionWords(), ActionWords(global:"全局设置", open:"打开文件", edit:"编辑",
                                             browse:"浏览文件", ok:"确定", all:"所有操作", path:"输入文件路径", back:"“后退”箭头")]
        // Options+ may have a different language from the OS and from this app.
        let dir = URL(fileURLWithPath:"/Library/Application Support/Logitech.localized/LogiOptionsPlus/logioptionsplus_agent.app/Contents/Resources/data/strings")
        let keys: Set<String> = ["APP_SPECIFIC_GLOBAL_SETTINGS","ASSIGNMENT_NAME_OPEN_FILE",
            "ASSIGNMENT_ACTION_EDIT","OPEN_FILE_SELECTION","APP_SPECIFIC_MODAL_BUTTON_OK",
            "ALL_ACTIONS","OPEN_FILE_INPUT_PLACEHOLDER","BACK"]
        for file in (try? FileManager.default.contentsOfDirectory(at:dir,includingPropertiesForKeys:nil)) ?? [] where file.pathExtension == "yaml" {
            guard let raw = try? String(contentsOf:file,encoding:.utf8) else { continue }
            var d = [String:String]()
            raw.enumerateLines { line, _ in
                guard let colon = line.firstIndex(of:":") else { return }
                let key = String(line[..<colon])
                guard keys.contains(key) else { return }
                let val = line[line.index(after:colon)...].trimmingCharacters(in:.whitespaces)
                    .trimmingCharacters(in:CharacterSet(charactersIn:"\"'"))
                if !val.isEmpty && val.count < 90 { d[key] = val }
            }
            if let global=d["APP_SPECIFIC_GLOBAL_SETTINGS"], let open=d["ASSIGNMENT_NAME_OPEN_FILE"],
               let edit=d["ASSIGNMENT_ACTION_EDIT"], let browse=d["OPEN_FILE_SELECTION"],
               let ok=d["APP_SPECIFIC_MODAL_BUTTON_OK"], let path=d["OPEN_FILE_INPUT_PLACEHOLDER"] {
                list.insert(ActionWords(global:global,open:open,edit:edit,browse:browse,ok:ok,
                                        all:d["ALL_ACTIONS"] ?? "",path:path,back:d["BACK"] ?? ""),at:0)
            }
        }
        return list
    }()
}

private func axRead(_ e:AXUIElement,_ key:String) -> CFTypeRef? {
    var result: CFTypeRef?
    guard AXUIElementCopyAttributeValue(e,key as CFString,&result) == .success else { return nil }
    return result
}

// Snapshot the current window only. No keyboard/mouse event capture.
private final class Item {
    let elem: AXUIElement
    let role: String
    let name: String
    let value: String
    let placeholder: String
    let enabled: Bool
    let frame: CGRect
    var children = [Item]()
    static let attrs = ["AXRole","AXTitle","AXDescription","AXValue","AXPlaceholderValue",
                        "AXEnabled","AXPosition","AXSize","AXChildren"] as CFArray
    init(_ elem:AXUIElement, depth:Int, budget:inout Int) {
        self.elem = elem
        budget -= 1
        var raw: CFArray?
        AXUIElementCopyMultipleAttributeValues(elem,Self.attrs,AXCopyMultipleAttributeOptions(rawValue:0),&raw)
        let v = raw as? [Any] ?? []
        func text(_ i:Int) -> String { v.indices.contains(i) ? v[i] as? String ?? "" : "" }
        role = text(0)
        value = text(3)
        name = [text(1),text(2),text(3)].first(where:{ !$0.isEmpty })?.trimmingCharacters(in:.whitespacesAndNewlines) ?? ""
        placeholder = text(4)
        enabled = v.count > 5 ? (v[5] as? Bool ?? true) : true
        var pos = CGPoint.zero, size = CGSize.zero
        if v.count > 7, CFGetTypeID(v[6] as CFTypeRef) == AXValueGetTypeID(),
           CFGetTypeID(v[7] as CFTypeRef) == AXValueGetTypeID() {
            AXValueGetValue(v[6] as! AXValue, .cgPoint, &pos)
            AXValueGetValue(v[7] as! AXValue, .cgSize, &size)
        }
        frame = CGRect(origin:pos,size:size)
        if depth < 22, v.count > 8, let kids = v[8] as? [AXUIElement] {
            for kid in kids where budget > 0 { children.append(Item(kid,depth:depth+1,budget:&budget)) }
        }
    }
    var flat:[Item] { [self]+children.flatMap { $0.flat } }
    var button:Bool { role == "AXButton" }
    var field:Bool { role == "AXTextField" || role == "AXComboBox" }
    func named(_ label:String) -> Bool { !label.isEmpty && name.caseInsensitiveCompare(label) == .orderedSame }
    func hasDevice() -> Bool { name.lowercased().contains("m575 for business") || name.lowercased().contains("m575 商用版") }
}

private extension Array where Element == Item {
    var only:Item? { count == 1 ? first : nil }
    func button(_ label:String) -> Item? { filter{$0.button && $0.enabled && $0.named(label)}.only }
    func slots(_ key:MouseKey) -> Item? {
        // A device image followed by three callouts. Confirm both the accessibility
        // order and their relative geometry, independent of window position or DPI.
        let groups = compactMap { group -> [Item]? in
            guard group.role == "AXGroup" || group.role == "AXGeneric" else { return nil }
            let pins = group.children.compactMap { wrapper -> Item? in
                var item = wrapper
                while !item.button && item.role == "AXGroup" && item.children.count == 1 {
                    item = item.children[0]
                }
                return item.button && item.flat.dropFirst().contains(where:{$0.button}) ? item : nil
            }
            guard pins.count == 3 else { return nil }
            return pins
        }
        guard groups.count == 1, let index=AssignmentLayout.index(for:key,frames:groups[0].map({$0.frame})) else { return nil }
        return groups[0][index]
    }
}

private final class OptionsDriver {
    let app:NSRunningApplication
    let key:MouseKey
    let root:AXUIElement
    var stage = "A1"
    init(app:NSRunningApplication,key:MouseKey) {
        self.app=app
        self.key=key
        root = AXUIElementCreateApplication(app.processIdentifier)
        AXUIElementSetMessagingTimeout(root,0.55)
    }
    var active:Bool { app.isActive && !app.isTerminated && AXIsProcessTrusted() }
    func tree() -> [Item] {
        guard active, let window=axRead(root,"AXMainWindow") ?? axRead(root,"AXFocusedWindow"),
              CFGetTypeID(window) == AXUIElementGetTypeID() else { return [] }
        var limit=330
        let all = Item(window as! AXUIElement,depth:0,budget:&limit).flat
        guard let web = all.first(where:{$0.role == "AXWebArea"}) else { return [] }
        return web.flat
    }
    func wait(_ seconds:Double = 2.5, until test: ([Item])->Bool) -> [Item]? {
        let end = ProcessInfo.processInfo.systemUptime + seconds
        repeat {
            let items=tree()
            if !items.isEmpty && test(items) { return items }
            Thread.sleep(forTimeInterval:0.09)
        } while ProcessInfo.processInfo.systemUptime < end
        return nil
    }
    func press(_ item:Item) -> Bool {
        guard active, item.enabled else { return false }
        let err = AXUIElementPerformAction(item.elem,kAXPressAction as CFString)
        return err == .success
    }
    func fill(_ item:Item,_ text:String) -> Bool {
        guard active, item.field, item.enabled else { return false }
        _ = AXUIElementSetAttributeValue(item.elem,kAXFocusedAttribute as CFString,kCFBooleanTrue)
        guard active, AXUIElementSetAttributeValue(item.elem,kAXValueAttribute as CFString,text as CFString) == .success else { return false }
        // Chromium may deliver the AX value after its input event. Both callers
        // verify the exact value again in a fresh snapshot before pressing anything.
        return true
    }
    func matches(_ items:[Item]) -> Bool {
        items.contains{$0.hasDevice()} && items.slots(key) != nil
    }
    func assign(_ file:URL, displayed:ButtonMap) -> String {
        let path=ActionFile.pickerPath(file)
        let initial = ButtonMap.read()
        guard path.hasPrefix("/"), initial.available else { return "bindUnavailable" }
        guard displayed == initial else { return "bindSafety" }
        // Tell Electron to expose its accessibility tree while a client is present.
        _ = AXUIElementSetAttributeValue(root,"AXManualAccessibility" as CFString,kCFBooleanTrue)
        guard var page = wait(10,until: { items in
            items.contains{$0.hasDevice()} && (items.slots(self.key) != nil ||
                items.contains{$0.button && $0.hasDevice() && $0.name.count<32 && $0.name.lowercased().hasPrefix("ergo m575")})
        }) else { return "bindPage" }
        if page.slots(key) == nil {
            stage = "A1b"
            let choices=page.filter{$0.button && $0.hasDevice() && $0.name.lowercased().hasPrefix("ergo m575") && $0.name.count<32}
            guard let device=choices.only, press(device),
                  let detail=wait(6,until:matches) else { return "bindPage" }
            page=detail
        }
        stage = "A2"
        guard let lang=ActionWords.locales.first(where:{page.button($0.global) != nil}),
              let global=page.button(lang.global) else { return "bindPage" }
        stage = "A3"
        guard !page.contains(where:{$0.field && ((!$0.value.isEmpty && $0.value != lang.open) ||
            $0.placeholder.caseInsensitiveCompare(lang.path) == .orderedSame)}) else { return "bindSafety" }
        // Start with the editor closed. An existing action list could still
        // refer to a different key if the click was ignored during a transition.
        var selector = global
        if page.contains(where:{$0.field}) {
            guard page.filter({$0.field}).only?.placeholder.lowercased() == "search" ||
                    page.contains(where:{$0.named(lang.all)}),
                  let back=page.button(lang.back), press(back),
                  let overview=wait(until:{ self.matches($0) && !$0.contains(where:{$0.field}) &&
                    $0.contains(where:{$0.role == "AXHeading" && $0.hasDevice()}) }),
                  let current=overview.button(lang.global) else {return "bindSafety"}
            selector = current
        }
        guard press(selector) else {return "bindPage"}
        Thread.sleep(forTimeInterval:0.25)
        stage = "A4"
        guard let main=wait(until:{self.matches($0) && $0.button(lang.global) != nil &&
                !$0.contains(where:{$0.field}) && $0.contains(where:{$0.role == "AXHeading" && $0.hasDevice()})}),
              let slot=main.slots(key),
              let target=slot.flat.dropFirst().filter({$0.button && !$0.named(lang.edit)}).only,
              press(target) else { return "bindPage" }
        stage = "A5"
        guard let selected=wait(until:{ self.matches($0) && $0.contains(where:{$0.field}) }),
              let chosen=selected.slots(key) else {return "bindPage"}
        stage = "A6"
        if selected.button(lang.browse) == nil {
            if AssignmentLayout.isFileAction(chosen.name,label:lang.open),
               let edit=chosen.flat.button(lang.edit) {
                guard press(edit) else { return "bindPage" }
            } else {
                guard let search=selected.filter({$0.field}).only, search.value.isEmpty,
                      selected.contains(where:{$0.role=="AXList" || $0.role=="AXListBox" || $0.named(lang.all) || $0.placeholder.lowercased()=="search"}),
                      fill(search,lang.open) else { return "bindSafety" }
                let find:([Item])->Item? = { items in
                    guard let input=items.filter({$0.field}).only, input.value == lang.open else { return nil }
                    let list = items.filter{ $0.button && $0.frame.minX >= input.frame.minX - 55 &&
                        $0.frame.midY > input.frame.midY && ($0.named(lang.open) || $0.named("label "+lang.open)) && $0.enabled }
                    return list.only
                }
                stage = "A7"
                func inSearch(_ page:[Item]) -> Bool {
                    self.matches(page) && page.button(lang.global) != nil && page.button(lang.browse) == nil &&
                    find(page) != nil && !MouseKey.allCases.contains { other in
                        other != self.key && page.slots(other)?.flat.button(lang.edit) != nil
                    }
                }
                // Search results are recreated when the panel animation finishes.
                // If the first press was dropped, retry only in the same search.
                guard wait(4,until:inSearch) != nil else {return "bindPage"}
                Thread.sleep(forTimeInterval:0.25)
                guard let results=wait(until:inSearch), let result=find(results),
                      ButtonMap.read() == initial else {return "bindSafety"}
                _ = press(result)
                if wait(1.3,until:{$0.button(lang.browse) != nil}) == nil {
                    let current=tree()
                    if inSearch(current), let same=find(current), ButtonMap.read() == initial {
                        _ = press(same)
                    }
                }
            }
        }
        stage = "A8"
        // Options+ displays the editor before updating the callout and enables
        // the save button only after a valid filename has been entered.
        func editing(_ items:[Item]) -> Bool {
            guard matches(items), items.button(lang.browse) != nil,
                  let pin=items.slots(key), pin.flat.contains(where:{ $0.button && $0.named(lang.edit) }),
                  AssignmentLayout.isFileAction(pin.name,label:lang.open),
                  let field=items.filter({$0.field}).only, field.enabled else { return false }
            return items.filter({ $0.button && $0.named(lang.ok) }).count == 1
        }
        guard let editor=wait(4,until:editing), let field=editor.filter({$0.field}).only,
              fill(field,path) else {return "bindUnverified"}
        Thread.sleep(forTimeInterval:0.16)
        stage = "A9"
        guard let final=wait(until:{editing($0) && $0.button(lang.ok) != nil &&
                $0.filter({$0.field}).only?.value == path }),
              let ok=final.button(lang.ok), press(ok) else {return "bindUnverified"}
        Thread.sleep(forTimeInterval:0.35)
        stage = "A10"
        guard wait(until:{ self.matches($0) && $0.button(lang.browse) == nil }) != nil else {return "bindUnverified"}
        for _ in 0..<23 {
            let stored = ButtonMap.read()
            if stored.active.contains(key) {
                let unchanged = MouseKey.allCases.filter { $0 != key }.allSatisfy { other in
                    stored.captions[other] == initial.captions[other] &&
                    stored.active.contains(other) == initial.active.contains(other) &&
                    stored.invalidPaths.contains(other) == initial.invalidPaths.contains(other)
                }
                return unchanged ? "bindSuccess" : "bindUnverified"
            }
            Thread.sleep(forTimeInterval:0.12)
        }
        return "bindUnverified"
    }
}
