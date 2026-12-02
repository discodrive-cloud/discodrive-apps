import CryptoKit
import XCTest

/// The mirror's state directory is keyed by the folder's volume and inode. The volume used
/// to be the device number (st_dev), which the system may assign anew at boot: the key then
/// changed, and the folder was set aside and downloaded again.
final class FullSyncStateTests: XCTestCase {
    private var root: URL!

    override func setUpWithError() throws {
        root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    override func tearDown() { try? FileManager.default.removeItem(at: root) }

    private func write(_ text: String, _ path: String) throws {
        let url = root.appendingPathComponent(path)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url)
    }

    private func read(_ url: URL) throws -> String { try String(contentsOf: url, encoding: .utf8) }

    func testIdentityUsesTheVolumeUUIDNotTheDeviceNumber() throws {
        let folder = root.appendingPathComponent("Sync")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let uuid = try XCTUnwrap(try folder.resourceValues(forKeys: [.volumeUUIDStringKey]).volumeUUIDString)
        let inode = try XCTUnwrap(try FileManager.default.attributesOfItem(atPath: folder.path)[.systemFileNumber] as? NSNumber)
        let id = try FullSyncStorage.identity(of: folder)
        XCTAssertEqual(id.volume, "uuid:" + uuid)
        XCTAssertEqual(id.inode, "\(inode)")
    }

    func testLegacyVolumesCoverTheCurrentAndOtherDeviceNumbers() throws {
        let folder = root.appendingPathComponent("Sync")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let device = try XCTUnwrap(try FileManager.default.attributesOfItem(atPath: folder.path)[.systemNumber] as? NSNumber)
        let volumes = try FullSyncStorage.legacyVolumes(of: folder)
        XCTAssertEqual(volumes.first, "\(device)")
        XCTAssertTrue(volumes.contains("\((1 << 24) | 14)"))
        XCTAssertTrue(volumes.contains("\((1 << 24) | 300)"))
    }

    func testLegacyKeyMatchesTheOldFormula() {
        // The key the app wrote before: SHA-256 of server, token, st_dev and inode, newline-joined.
        let expected = SHA256.hash(data: Data("https://s/\nt\n16777230\n42".utf8)).map { String(format: "%02x", $0) }.joined()
        XCTAssertEqual(FullSyncStorage.stateKey(server: "https://s/", token: "t", volume: "16777230", inode: "42"), expected)
    }

    func testLocateStateAdoptsTheNewestLegacyState() throws {
        try write("older", "base/legacy-older/state.db")
        try write("newer", "base/legacy-newer/state.db")
        try write("", "base/legacy-newer/prepared")
        let past = Date(timeIntervalSinceNow: -3600)
        try FileManager.default.setAttributes([.modificationDate: past],
                                              ofItemAtPath: root.appendingPathComponent("base/legacy-older/state.db").path)
        let base = root.appendingPathComponent("base")
        let state = try FullSyncStorage.locateState(in: base, key: "current") { ["missing", "legacy-older", "legacy-newer"] }
        XCTAssertEqual(state.lastPathComponent, "current")
        XCTAssertEqual(try read(state.appendingPathComponent("state.db")), "newer")
        XCTAssertFalse(FileManager.default.fileExists(atPath: base.appendingPathComponent("legacy-newer").path))
        XCTAssertTrue(FileManager.default.fileExists(atPath: base.appendingPathComponent("legacy-older").path))
        // The adopted mirror is not set aside again.
        try write("synced", "Sync/note.md")
        let folder = root.appendingPathComponent("Sync")
        XCTAssertNil(try FullSyncStorage.prepare(folder: folder, state: state, backups: root.appendingPathComponent("Backups")))
        XCTAssertEqual(try read(folder.appendingPathComponent("note.md")), "synced")
    }

    func testLocateStateKeepsTheCurrentState() throws {
        try write("current", "base/current/state.db")
        try write("legacy", "base/legacy/state.db")
        var asked = false
        let state = try FullSyncStorage.locateState(in: root.appendingPathComponent("base"), key: "current") { asked = true; return ["legacy"] }
        XCTAssertFalse(asked)
        XCTAssertEqual(try read(state.appendingPathComponent("state.db")), "current")
    }

    func testLocateStateReplacesAnIncompleteCurrentState() throws {
        try write("/tmp/x", "base/current/backup-path")
        try write("legacy", "base/legacy/state.db")
        let state = try FullSyncStorage.locateState(in: root.appendingPathComponent("base"), key: "current") { ["legacy"] }
        XCTAssertEqual(try read(state.appendingPathComponent("state.db")), "legacy")
    }

    func testLocateStateCreatesAFreshState() throws {
        let state = try FullSyncStorage.locateState(in: root.appendingPathComponent("base"), key: "current") { ["none"] }
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: state.path), [])
    }

}
