import Foundation
import CoreGraphics

@main
struct LogicTests {
    static func main() throws {
        let suffix = "Applications/M575 Toggle.app/Contents/Resources/M575 Toggle.dpi575"
        for homePath in ["/Users/alex", "/Users/lin chen", "/Volumes/Data/用户/小明"] {
            let home = URL(fileURLWithPath: homePath, isDirectory: true)
            let file = home.appendingPathComponent(suffix)
            let path = ActionFile.pickerPath(file)
            precondition(path == homePath + "/" + suffix && ActionFile.resolve(path)?.path == file.path)
            for absolute in ["/" + suffix, "/Volumes/Tools/" + suffix, "/Volumes/100% #1/测试 甲/" + suffix, homePath + "-other/" + suffix] {
                let other = URL(fileURLWithPath: absolute)
                precondition(ActionFile.pickerPath(other) == absolute)
                precondition(ActionFile.resolve(absolute)?.path == absolute)
            }
        }
        precondition(ActionFile.resolve("~another/secret") == nil && ActionFile.resolve("relative") == nil)
        for invalid in ["~/" + suffix, "\\~/" + suffix, "Applications/Mouse", "/bad\0/path"] {
            precondition(ActionFile.resolve(invalid) == nil)
        }
        let pins = [CGRect(x: 830, y: 375, width: 98, height: 48),
                    CGRect(x: 675, y: 260, width: 160, height: 105),
                    CGRect(x: 610, y: 390, width: 130, height: 60)]
        for (index, key) in [MouseKey.middle, .front, .back].enumerated() {
            precondition(AssignmentLayout.index(for: key, frames: pins) == index)
            precondition(AssignmentLayout.index(for: key, frames: pins.map { $0.offsetBy(dx: -1200, dy: -400) }) == index)
            precondition(AssignmentLayout.index(for: key, frames: [pins[0],pins[2],pins[1]]) == nil)
            precondition(AssignmentLayout.index(for: key, frames: [pins[1],pins[0],pins[2]]) == nil)
            precondition(AssignmentLayout.index(for: key, frames: [.zero,pins[1],pins[2]]) == nil)
            precondition(AssignmentLayout.index(for: key, frames: [pins[0],pins[1]]) == nil)
        }
        precondition(AssignmentLayout.isFileAction("打开文件 未选择文件 编辑", label: "打开文件"))
        precondition(AssignmentLayout.isFileAction("OPEN FILE M575 Toggle.dpi575", label: "Open file"))
        precondition(!AssignmentLayout.isFileAction("打开文件夹 编辑", label: "打开文件"))
        precondition(!AssignmentLayout.isFileAction("Open folder", label: "Open file"))
        print("Button geometry and file action checks passed")
        let legacy = ButtonMap(available: true, invalidPaths: [.front])
        for manual in [nil, MouseKey.front] {
            let diagram = Diagram(map: legacy, manual: manual)
            precondition(diagram.highlighted.isEmpty && diagram.hint == "invalidPath")
        }
        print("Action paths passed (3 different home folders, system and custom installs)")
        precondition(Scale.intervals == 38 && Scale.value(0.5) == 1050)
        precondition(Scale.position(-10) == 0 && Scale.position(5000) == 1)
        precondition(Scale.value(-0.1) == 100 && Scale.value(1.05) == 2000)
        for i in 0...38 {
            let dpi = 100 + 50 * i
            let point = Double(i) / 38
            precondition(Scale.valid(dpi) && !Scale.valid(dpi + 1))
            precondition(Scale.position(dpi) == point && Scale.value(point) == dpi)
            precondition(Scale.value(point - 0.49 / 38) == dpi && Scale.value(point + 0.49 / 38) == dpi)
        }
        for i in 0...3800 {
            precondition(Scale.value(Double(i) / 3800) == 100 + 50 * ((i + 50) / 100), "Linear drag sample \(i)")
        }
        print("Linear track passed (39 stops, 3,801 samples)")

        precondition(Diagram(map: ButtonMap()).hint == "noMap")
        precondition(Diagram(map: ButtonMap(available: true)).hint == "unbound")
        var labelKeys = Set<String>()
        for mask in 0..<8 {
            let keys = Set(MouseKey.allCases.enumerated().compactMap { mask & (1 << $0.offset) != 0 ? $0.element : nil })
            let map = ButtonMap(available: true, active: keys,
                                captions: [.front: "osx_back", .back: "osx_screen_capture", .middle: "middle_button"])
            let diagram = Diagram(map: map)
            precondition(diagram.highlighted == keys)
            if keys.count > 1 { precondition(diagram.hint == "multiHint") }
            if keys.count == 1 { precondition(diagram.hint == keys.first!.rawValue + "Hint") }
            labelKeys.insert(diagram.hint)
            for key in MouseKey.allCases {
                precondition((diagram.label(key) == "speedShort") == keys.contains(key))
                labelKeys.insert(diagram.label(key))
                let manual = Diagram(map: map, manual: key)
                precondition(manual.highlighted == [key] && manual.hint == "manualHint")
            }
        }
        print("Diagram passed (all button combinations and overrides)")
        for (tag, expected) in ["zh-HK": Language.traditional, "zh_Hant_CN": .traditional, "zh-TW": .traditional,
                                 "zh-Hans-HK": .simplified, "zh": .simplified, "zh-CN": .simplified,
                                 "de-AT": .de, "es-419": .es, "ja-JP": .ja, "ko-KR": .ko, "fr-FR": .fr, "en-GB": .en] {
            precondition(Language.system.resolved(preferred: [tag]) == expected)
        }
        precondition(Language.system.resolved(preferred: ["it-IT", "fr-CA"]) == .fr)
        precondition(Language.system.resolved(preferred: ["it-IT"]) == .en)
        precondition(Language.de.resolved(preferred: ["zh-CN"]) == .de)
        let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
        let resources = root.appendingPathComponent("Localization")
        let plist = try Data(contentsOf: root.appendingPathComponent("Info.plist"))
        let info = try PropertyListSerialization.propertyList(from: plist, format: nil) as! [String: Any]
        let languages = Language.allCases.filter { $0 != .system }
        precondition(Set(info["CFBundleLocalizations"] as! [String]) == Set(languages.map(\.rawValue)))
        let english = Strings.read(.en, from: resources)
        let keys = Set(english.keys)
        precondition(keys.count >= 82 && labelKeys.isSubset(of: keys))
        precondition(Set(["copyPath","pasteStep","dynamicPathHint","invalidPath","bindTitle","bindAction",
            "bindEdit","bindNote","bindManual","bindAccess","bindPermission","bindSuccess","bindProgress",
            "bindSafety","bindPage","bindUnverified","bindUnavailable","backgroundHint"]).isSubset(of: keys))
        let errors = try String(contentsOf: root.appendingPathComponent("Toggle.m"), encoding: .utf8).components(separatedBy: "\"")
            .filter { $0.hasPrefix("error.") }
        precondition(!errors.isEmpty && Set(errors).isSubset(of: keys))
        for language in languages {
            let raw = Strings.read(language, from: resources)
            precondition(Set(raw.keys) == keys && raw.values.allSatisfy { !$0.isEmpty }, "Missing strings \(language)")
            precondition(Strings(language, resources: resources).translations == raw)
        }
        print("Localization passed (\(languages.count) languages, \(keys.count) entries each)")
    }
}
