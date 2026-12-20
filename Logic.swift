import Foundation
import CoreGraphics

enum Scale {
    static let minimum = 100, maximum = 2000, step = 50
    static let intervals = (maximum - minimum) / step
    static func position(_ dpi: Int) -> Double {
        Double(min(maximum, max(minimum, dpi)) - minimum) / Double(maximum - minimum)
    }
    static func value(_ position: Double) -> Int {
        // An exact half step can be represented one ulp below halfway after scaling.
        let steps = min(1, max(0, position)) * Double(intervals)
        return minimum + Int(steps.nextUp.rounded()) * step
    }
    static func valid(_ dpi: Int) -> Bool {
        (minimum...maximum).contains(dpi) && dpi % step == 0
    }
}

// Options+ exposes the three callouts in wheel, front, back order. Refuse
// to guess when the on-screen arrangement and that order disagree.
enum AssignmentLayout {
    static func index(for key: MouseKey, frames: [CGRect]) -> Int? {
        guard frames.count == 3, frames.allSatisfy({ !$0.isEmpty && $0.midX.isFinite && $0.midY.isFinite }) else { return nil }
        let middle = frames[0], front = frames[1], rear = frames[2]
        guard middle.midX > max(front.midX, rear.midX), front.midY < rear.midY else { return nil }
        switch key { case .middle: return 0; case .front: return 1; case .back: return 2 }
    }

    static func isFileAction(_ caption: String, label: String) -> Bool {
        let title = caption.lowercased(), action = label.lowercased()
        return !action.isEmpty && (title == action || title.hasPrefix(action + " "))
    }
}

// A manual choice is a diagram preference only. Never change Options+ assignments.
struct Diagram {
    var map: ButtonMap
    var manual: MouseKey?

    var highlighted: Set<MouseKey> {
        if let manual { return map.invalidPaths.contains(manual) ? [] : [manual] }
        return map.available ? map.active : []
    }

    var hint: String {
        if !map.invalidPaths.isEmpty { return "invalidPath" }
        if manual != nil { return "manualHint" }
        if !map.available { return "noMap" }
        guard let key = highlighted.first else { return "unbound" }
        return highlighted.count > 1 ? "multiHint" : key.rawValue + "Hint"
    }

    func label(_ key: MouseKey) -> String {
        if highlighted.contains(key) { return "speedShort" }
        guard map.available, let preset = map.captions[key], !map.active.contains(key) else {
            return key.rawValue
        }
        switch preset {
        case "osx_copy": return "copy"
        case "osx_paste": return "paste"
        case "osx_cut": return "cut"
        case "osx_back", "osx_forward", "middle_button", "osx_screen_capture",
             "open_application", "open_file", "change_pointer_speed", "volume_up",
             "volume_down", "volume_mute", "media_play_pause", "none": return preset
        default: return key.rawValue
        }
    }
}

enum Language: String, CaseIterable {
    case system, simplified = "zh-Hans", traditional = "zh-Hant", en, ja, ko, fr, de, es

    var nativeName: String {
        switch self {
        case .system: return "System"
        case .simplified: return "简体中文"
        case .traditional: return "繁體中文"
        case .en: return "English"
        case .ja: return "日本語"
        case .ko: return "한국어"
        case .fr: return "Français"
        case .de: return "Deutsch"
        case .es: return "Español"
        }
    }

    func resolved(preferred: [String] = Locale.preferredLanguages) -> Self {
        if self != .system { return self }
        for tag in preferred {
            let parts = tag.lowercased().split(whereSeparator: { $0 == "-" || $0 == "_" }).map(String.init)
            guard let code = parts.first else { continue }
            if code == "zh" {
                if parts.contains("hans") { return .simplified }
                return parts.contains(where: { ["hant", "tw", "mo", "hk"].contains($0) }) ? .traditional : .simplified
            }
            if let match = Self(rawValue: code), match != .system { return match }
        }
        return .en
    }
}

struct Strings {
    let language: Language
    let translations: [String: String]

    static func read(_ language: Language, from resources: URL) -> [String: String] {
        let url = resources.appendingPathComponent(language.rawValue + ".lproj/Localizable.strings")
        guard let data = try? Data(contentsOf: url),
              let values = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: String]
        else { return [:] }
        return values
    }

    init(_ choice: Language, resources: URL = Bundle.main.resourceURL ?? Bundle.main.bundleURL) {
        language = choice.resolved()
        var strings = Self.read(.en, from: resources)
        if language != .en { strings.merge(Self.read(language, from: resources)) { _, localized in localized } }
        translations = strings
    }
    subscript(_ key: String) -> String { translations[key] ?? key }
}
