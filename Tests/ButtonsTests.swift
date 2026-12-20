import Foundation
import SQLite3

@main
struct ButtonsTests {
    typealias Object = [String: Any]
    static let front = "m575-2b02f_c86", back = "m575-2b02f_c83", middle = "m575-2b02f_c82"

    static func slot(_ id: String, _ preset: String, path: String? = nil, type: String = "OPEN_FILE_FOLDER") -> Object {
        let name = "card_global_presets_" + preset
        var card: Object = ["id": name]
        if let path {
            card["macro"] = ["type": type, "openFileFolder": ["path": path]] as Object
        }
        return ["slotId": id, "cardId": name, "card": card]
    }

    static func settings(_ global: [Object], app: [Object] = []) -> Object {
        func profile(_ id: String, _ assignments: [Object], active: Bool = true) -> Object {
            ["name": "PROFILE_NAME_DEFAULT", "id": id, "applicationId": id,
             "activeForApplication": active, "assignments": assignments]
        }
        return [
            "applications": ["applications": [
                ["name": "Test App", "applicationId": "app"],
                ["name": "APPLICATION_NAME_DESKTOP", "applicationId": "desktop"]
            ]],
            "profile_keys": ["profile-app", "profile-desktop", "profile-inactive"],
            "profile-desktop": profile("desktop", global),
            "profile-app": profile("app", app),
            "profile-inactive": profile("desktop", app, active: false),
            "profile-stale": profile("desktop", app)
        ]
    }

    static func main() throws {
        let fm = FileManager.default
        let dir = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: dir, withIntermediateDirectories: false)
        defer { try? fm.removeItem(at: dir) }
        let database = dir.appendingPathComponent("settings.db")
        let action = dir.appendingPathComponent("M575 Toggle.dpi575")
        let sibling = dir.appendingPathComponent("Copy/M575 Toggle.dpi575")
        try fm.createDirectory(at: sibling.deletingLastPathComponent(), withIntermediateDirectories: false)
        try Data().write(to: action)
        try Data().write(to: sibling)
        func read() -> ButtonMap { ButtonMap.read(database: database, action: action) }
        precondition(read() == ButtonMap() && !fm.fileExists(atPath: database.path), "A missing database must not be created")

        var db: OpaquePointer?
        precondition(sqlite3_open(database.path, &db) == SQLITE_OK)
        defer { sqlite3_close(db) }
        precondition(read() == ButtonMap(), "Missing table")
        precondition(sqlite3_exec(db, "CREATE TABLE data(_id INTEGER PRIMARY KEY, file BLOB NOT NULL)", nil, nil, nil) == SQLITE_OK)
        precondition(read() == ButtonMap(), "Empty table")
        func write(_ data: Data) {
            data.withUnsafeBytes { bytes in
                var statement: OpaquePointer?
                defer { sqlite3_finalize(statement) }
                precondition(sqlite3_prepare_v2(db, "REPLACE INTO data VALUES(1, ?)", -1, &statement, nil) == SQLITE_OK)
                precondition(sqlite3_bind_blob(statement, 1, bytes.baseAddress, Int32(bytes.count), nil) == SQLITE_OK)
                precondition(sqlite3_step(statement) == SQLITE_DONE)
            }
        }
        func check(_ payload: Object, _ expected: ButtonMap, line: UInt = #line) throws {
            write(try JSONSerialization.data(withJSONObject: payload))
            precondition(read() == expected, "Fixture mismatch at line \(line)")
        }
        write(Data("{broken".utf8))
        precondition(read() == ButtonMap(), "Malformed JSON")
        try check([:], ButtonMap())

        let f = slot(front, "open_file", path: action.path)
        let b = slot(back, "open_file", path: action.path)
        let m = slot(middle, "open_file", path: action.path)
        let oldPath = "~/Applications/M575 Toggle.app/Contents/Resources/M575 Toggle.dpi575"
        for stale in [oldPath, "\\" + oldPath, "/old/" + oldPath, "\"" + oldPath + "\""] {
            try check(settings([slot(front, "open_file", path: stale), b,
                                slot(middle, "open_file", path: "~/Documents/unrelated.txt")]),
                      ButtonMap(available: true, active: [.back],
                                captions: [.front: "open_file", .back: "open_file", .middle: "open_file"],
                                invalidPaths: [.front]))
        }
        try check(settings([f, slot(back, "osx_screen_capture"), slot(middle, "middle_button")], app: [b]),
                  ButtonMap(available: true, active: [.front],
                            captions: [.front: "open_file", .back: "osx_screen_capture", .middle: "middle_button"]))
        try check(settings([b, m], app: [f]),
                  ButtonMap(available: true, active: [.back, .middle], captions: [.back: "open_file", .middle: "open_file"]))
        try check(settings([], app: [f]), ButtonMap(available: true))
        try check(settings([slot("m575-other_c86", "open_file", path: action.path),
                            slot(front, "change_pointer_speed"), slot(back, "osx_back"),
                            slot(middle, "open_application", path: action.path)]),
                  ButtonMap(available: true, captions: [.front: "change_pointer_speed", .back: "osx_back", .middle: "open_application"]))
        try check(settings([slot(front, "open_file", path: sibling.path),
                            slot(back, "open_file", path: action.path, type: "OTHER"),
                            slot(middle, "open_file")]),
                  ButtonMap(available: true, captions: [.front: "open_file", .back: "open_file", .middle: "open_file"]))
        try check(settings([["slotId": front, "cardId": "unknown"]]), ButtonMap(available: true))
        try check(settings([f, slot(front, "osx_back")]), ButtonMap())
        var noDesktop = settings([f], app: [m])
        noDesktop["profile_keys"] = ["profile-app"]
        try check(noDesktop, ButtonMap())
        var ambiguous = settings([f], app: [b])
        ambiguous["profile_keys"] = ["profile-desktop", "profile-stale"]
        try check(ambiguous, ButtonMap())

        try check(settings([b]), ButtonMap(available: true, active: [.back], captions: [.back: "open_file"]))
        precondition(ButtonMap.read(database: database, action: nil) == ButtonMap())
        try fm.removeItem(at: action)
        precondition(read() == ButtonMap(), "Missing action file")
        print("ButtonsTests passed")
    }
}
