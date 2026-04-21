import Foundation

extension AppPersistence {
    static func withTestingBaseURL<T>(
        _ baseURL: URL,
        perform: () throws -> T
    ) rethrows -> T {
        testingBaseURLLock.lock()
        testingBaseURLOverride = baseURL
        defer {
            testingBaseURLOverride = nil
            testingBaseURLLock.unlock()
        }
        return try perform()
    }

    static func withTemporaryTestingBaseURL<T>(
        perform: (URL) throws -> T
    ) throws -> T {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }
        return try withTestingBaseURL(tmp) { try perform(tmp) }
    }

    static func withTemporaryTestingFile<T>(
        named fileName: String,
        contents: String,
        perform: (URL) throws -> T
    ) throws -> T {
        let tmp = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tmp) }
        let fileURL = tmp.appendingPathComponent(fileName, isDirectory: false)
        try contents.write(to: fileURL, atomically: true, encoding: .utf8)
        return try perform(fileURL)
    }

    static func fileContentsForTesting(at fileURL: URL) throws -> String {
        try String(contentsOf: fileURL, encoding: .utf8)
    }

    static func writeRawSnapshotForTesting(_ jsonString: String) throws {
        let directory = snapshotURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try jsonString.write(to: snapshotURL, atomically: true, encoding: .utf8)
    }

}
