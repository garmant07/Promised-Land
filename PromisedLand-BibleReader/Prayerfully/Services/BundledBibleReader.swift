import Foundation
import SQLite3

// Equivalent to SQLite's SQLITE_TRANSIENT macro (-1 cast to the C destructor type).
// Tells SQLite to copy the bound string before sqlite3_bind_text returns.
// unsafeBitCast is intentional and mirrors the original C macro definition.
private nonisolated var SQLITE_TRANSIENT: sqlite3_destructor_type {
    unsafeBitCast(-1 as Int, to: sqlite3_destructor_type.self)
}

/// Synchronous, read-only access to PrayerfullyBible.sqlite bundled in the app.
///
/// Every method opens a fresh connection and closes it before returning —
/// the OpaquePointer never escapes the function that created it, so no
/// non-Sendable state crosses a concurrency boundary. All methods are
/// nonisolated and safe to call from any executor.
struct BundledBibleReader {

    // MARK: - Chapter query

    /// Returns all verses for one chapter, ordered by verse number.
    nonisolated static func verses(
        translation: String,
        bookID: String,
        chapter: Int
    ) throws -> [(verse: Int, text: String)] {
        let db = try openDatabase()
        defer { sqlite3_close(db) }

        let sql = "SELECT verse, text FROM verses WHERE translation = ? AND book_id = ? AND chapter = ? ORDER BY verse"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw BundledBibleError.queryFailed(errmsg(db))
        }
        defer { sqlite3_finalize(stmt) }

        sqlite3_bind_text(stmt, 1, translation, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 2, bookID,      -1, SQLITE_TRANSIENT)
        sqlite3_bind_int( stmt, 3, Int32(chapter))

        var rows: [(verse: Int, text: String)] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            rows.append((verse: Int(sqlite3_column_int(stmt, 0)),
                         text: columnText(stmt, 1)))
        }
        return rows
    }

    // MARK: - Verse-range query

    /// Returns verses in one chapter between startVerse and endVerse (inclusive).
    /// Pass endVerse: Int.max to read through the end of the chapter.
    nonisolated static func verses(
        translation: String,
        bookID: String,
        chapter: Int,
        startVerse: Int,
        endVerse: Int
    ) throws -> [(verse: Int, text: String)] {
        let db = try openDatabase()
        defer { sqlite3_close(db) }

        let sql = """
            SELECT verse, text FROM verses
            WHERE translation = ? AND book_id = ? AND chapter = ?
              AND verse >= ? AND verse <= ?
            ORDER BY verse
            """
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw BundledBibleError.queryFailed(errmsg(db))
        }
        defer { sqlite3_finalize(stmt) }

        sqlite3_bind_text(stmt, 1, translation, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 2, bookID,      -1, SQLITE_TRANSIENT)
        sqlite3_bind_int( stmt, 3, Int32(chapter))
        sqlite3_bind_int( stmt, 4, Int32(clampedToInt32(startVerse)))
        sqlite3_bind_int( stmt, 5, Int32(clampedToInt32(endVerse)))

        var rows: [(verse: Int, text: String)] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            rows.append((verse: Int(sqlite3_column_int(stmt, 0)),
                         text: columnText(stmt, 1)))
        }
        return rows
    }

    // MARK: - Full-text search

    /// Full-text LIKE search across a translation.
    /// query is wrapped with % automatically; up to limit rows are returned.
    nonisolated static func search(
        translation: String,
        query: String,
        limit: Int = 20
    ) throws -> [(bookID: String, chapter: Int, verse: Int, text: String)] {
        let db = try openDatabase()
        defer { sqlite3_close(db) }

        let sql = "SELECT book_id, chapter, verse, text FROM verses WHERE translation = ? AND text LIKE ? LIMIT ?"
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw BundledBibleError.queryFailed(errmsg(db))
        }
        defer { sqlite3_finalize(stmt) }

        let pattern = "%\(query)%"
        sqlite3_bind_text(stmt, 1, translation, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(stmt, 2, pattern,     -1, SQLITE_TRANSIENT)
        sqlite3_bind_int( stmt, 3, Int32(clampedToInt32(limit)))

        var rows: [(bookID: String, chapter: Int, verse: Int, text: String)] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            rows.append((
                bookID:  columnText(stmt, 0),
                chapter: Int(sqlite3_column_int(stmt, 1)),
                verse:   Int(sqlite3_column_int(stmt, 2)),
                text:    columnText(stmt, 3)
            ))
        }
        return rows
    }

    // MARK: - Private helpers

    private nonisolated static func openDatabase() throws -> OpaquePointer {
        guard let url = Bundle.main.url(forResource: "PrayerfullyBible", withExtension: "sqlite") else {
            throw BundledBibleError.databaseNotFound
        }
        var db: OpaquePointer?
        let code = sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READONLY | SQLITE_OPEN_FULLMUTEX, nil)
        guard code == SQLITE_OK, let db else {
            throw BundledBibleError.openFailed(code)
        }
        return db
    }

    private nonisolated static func columnText(_ stmt: OpaquePointer?, _ col: Int32) -> String {
        guard let ptr = sqlite3_column_text(stmt, col) else { return "" }
        return String(cString: ptr)
    }

    private nonisolated static func errmsg(_ db: OpaquePointer?) -> String {
        guard let db else { return "unknown" }
        return String(cString: sqlite3_errmsg(db))
    }

    private nonisolated static func clampedToInt32(_ n: Int) -> Int {
        min(max(n, Int(Int32.min)), Int(Int32.max))
    }
}

// MARK: - Error type

enum BundledBibleError: Error, LocalizedError, Sendable {
    case databaseNotFound
    case openFailed(Int32)
    case queryFailed(String)
    case referenceNotFound(String)

    var errorDescription: String? {
        switch self {
        case .databaseNotFound:
            "PrayerfullyBible.sqlite is missing from the app bundle."
        case .openFailed(let code):
            "Could not open bundled Bible database (SQLite error \(code))."
        case .queryFailed(let msg):
            "Bundled Bible query failed: \(msg)."
        case .referenceNotFound(let ref):
            "\(ref) was not found in the bundled Bible."
        }
    }
}
