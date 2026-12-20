import Foundation
import SQLite3

// The Options+ text field stores a literal filesystem path, not a shell expression.
enum ActionFile {
    static var url: URL? {
        guard let file = Bundle.main.url(forResource: "M575 Toggle", withExtension: "dpi575"),
              FileManager.default.isReadableFile(atPath: file.path) else { return nil }
        return file
    }

    static func pickerPath(_ file: URL) -> String {
        // Bundle URLs come from this installation. Preserve spaces and Unicode verbatim.
        file.path
    }

    static func resolve(_ path: String) -> URL? {
        guard path.hasPrefix("/"), !path.utf8.contains(0) else { return nil }
        return URL(fileURLWithPath: path, isDirectory: false)
    }

    static func looksLikeAction(_ path: String) -> Bool {
        // Diagnose a stale or pasted shorthand binding, but never execute a repaired guess.
        let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "\"'“”"))
        return trimmed.hasSuffix(".app/Contents/Resources/M575 Toggle.dpi575")
    }
}

enum MouseKey: String, CaseIterable, Hashable {
    case front, back, middle
}

struct ButtonMap: Equatable {
    var available = false
    var active: Set<MouseKey> = []
    var captions: [MouseKey: String] = [:]
    var invalidPaths: Set<MouseKey> = []

    private static let slots: [String: MouseKey] = [
        "m575-2b02f_c86": .front,
        "m575-2b02f_c83": .back,
        "m575-2b02f_c82": .middle
    ]

    static func read() -> ButtonMap {
        let database = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/LogiOptionsPlus/settings.db")
        return read(database: database, action: ActionFile.url)
    }

    static func read(database: URL, action: URL?) -> ButtonMap {
        guard let action, action.isFileURL, action.pathExtension == "dpi575" else { return ButtonMap() }
        let target = action.resolvingSymlinksInPath()
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: target.path),
              attributes[.type] as? FileAttributeType == .typeRegular else { return ButtonMap() }

        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open_v2(database.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else { return ButtonMap() }
        sqlite3_busy_timeout(db, 100)
        var statement: OpaquePointer?
        defer { sqlite3_finalize(statement) }
        guard sqlite3_prepare_v2(db, "SELECT file FROM data WHERE _id = 1", -1, &statement, nil) == SQLITE_OK,
              sqlite3_step(statement) == SQLITE_ROW,
              let bytes = sqlite3_column_blob(statement, 0) else { return ButtonMap() }
        let data = Data(bytes: bytes, count: Int(sqlite3_column_bytes(statement, 0)))
        return decode(data, action: target)
    }

    private typealias Object = [String: Any]

    private static func decode(_ data: Data, action: URL) -> ButtonMap {
        // profile_keys indexes live profiles. Application-specific profiles can also
        // have a default name, so identify the global one by its desktop application.
        guard let root = try? JSONSerialization.jsonObject(with: data) as? Object,
              let keys = root["profile_keys"] as? [String],
              let applications = root["applications"] as? Object,
              let apps = applications["applications"] as? [Object] else { return ButtonMap() }
        let desktops = apps.filter { $0["name"] as? String == "APPLICATION_NAME_DESKTOP" }
        guard desktops.count == 1, let desktop = desktops[0]["applicationId"] as? String,
              !desktop.isEmpty else { return ButtonMap() }
        let global = keys.compactMap { key -> Object? in
            guard key.hasPrefix("profile-"), let profile = root[key] as? Object,
                  profile["applicationId"] as? String == desktop,
                  profile["activeForApplication"] as? Bool == true else { return nil }
            return profile
        }
        guard global.count == 1, let assignments = global[0]["assignments"] as? [Object] else { return ButtonMap() }

        var map = ButtonMap(available: true)
        var seen = Set<MouseKey>()
        let prefix = "card_global_presets_"
        for slot in assignments {
            guard let id = slot["slotId"] as? String, let key = slots[id] else { continue }
            guard seen.insert(key).inserted else { return ButtonMap() }
            guard let cardID = slot["cardId"] as? String, cardID.hasPrefix(prefix) else { continue }
            let preset = String(cardID.dropFirst(prefix.count))
            guard !preset.isEmpty else { continue }
            map.captions[key] = preset
            guard preset == "open_file", let card = slot["card"] as? Object,
                  card["id"] as? String == cardID,
                  let macro = card["macro"] as? Object, macro["type"] as? String == "OPEN_FILE_FOLDER",
                  let file = macro["openFileFolder"] as? Object, let path = file["path"] as? String else { continue }
            if ActionFile.resolve(path)?.resolvingSymlinksInPath() == action {
                map.active.insert(key)
            } else if ActionFile.looksLikeAction(path) {
                map.invalidPaths.insert(key)
            }
        }
        return map
    }
}
