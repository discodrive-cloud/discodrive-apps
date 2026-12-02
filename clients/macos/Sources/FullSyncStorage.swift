import CryptoKit
import Foundation

enum FullSyncStorage {
    static func prepare(folder: URL, state: URL, backups: URL) throws -> URL? {
        let fm = FileManager.default
        let marker = state.appendingPathComponent("prepared")
        let previous = state.appendingPathComponent("backup-path")
        if fm.fileExists(atPath: marker.path), fm.fileExists(atPath: state.appendingPathComponent("state.db").path) {
            return (try? String(contentsOf: previous, encoding: .utf8)).map { URL(fileURLWithPath: $0) }
        }
        let entries = try fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent != ".DS_Store" }
        var destination: URL?
        if !entries.isEmpty {
            let target = backups.appendingPathComponent("\(folder.lastPathComponent)-\(UUID().uuidString)")
            try fm.createDirectory(at: target, withIntermediateDirectories: true)
            // Save the location before moving anything so an interrupted preparation can
            // still be inspected. FileManager also handles moves between volumes.
            try target.path.write(to: previous, atomically: true, encoding: .utf8)
            for entry in entries { try fm.moveItem(at: entry, to: target.appendingPathComponent(entry.lastPathComponent)) }
            destination = target
        }
        try Data().write(to: marker, options: .atomic)
        return destination
    }

    /// Names a mirror's state directory: one per server, device token, volume and folder
    /// inode, so another account or a replacement folder never inherits deletion history.
    static func stateKey(server: String, token: String, volume: String, inode: String) -> String {
        SHA256.hash(data: Data("\(server)\n\(token)\n\(volume)\n\(inode)".utf8)).map { String(format: "%02x", $0) }.joined()
    }

    /// The folder's volume and inode. The volume is its UUID, not the device number: that is
    /// assigned when the volume is mounted and can differ after a restart, and a key holding
    /// it made the same folder look new — set aside and downloaded again.
    static func identity(of folder: URL) throws -> (volume: String, inode: String) {
        let attributes = try FileManager.default.attributesOfItem(atPath: folder.path)
        guard let device = attributes[.systemNumber] as? NSNumber,
              let inode = attributes[.systemFileNumber] as? NSNumber else { throw CocoaError(.fileReadUnknown) }
        if let uuid = try folder.resourceValues(forKeys: [.volumeUUIDStringKey]).volumeUUIDString {
            return ("uuid:" + uuid, "\(inode)")
        }
        return ("\(device)", "\(inode)")
    }

    /// Device numbers the folder's volume may have had when state was keyed by them: the
    /// current one first, then the others a volume is given at mount (major 1).
    static func legacyVolumes(of folder: URL) throws -> [String] {
        guard let device = try FileManager.default.attributesOfItem(atPath: folder.path)[.systemNumber] as? NSNumber else {
            throw CocoaError(.fileReadUnknown)
        }
        let current = device.intValue
        return ["\(current)"] + (0..<65536).map { (1 << 24) | $0 }.filter { $0 != current }.map { "\($0)" }
    }

    /// The state directory for key in base. When it holds no database yet, the newest state
    /// under one of the legacy keys — the same mirror recorded before the key changed — is
    /// moved there instead of starting over. legacy is only called when that lookup is needed.
    static func locateState(in base: URL, key: String, legacy: () -> [String]) throws -> URL {
        let fm = FileManager.default
        let dir = base.appendingPathComponent(key, isDirectory: true)
        if fm.fileExists(atPath: dir.appendingPathComponent("state.db").path) { return dir }
        let present = Set((try? fm.contentsOfDirectory(atPath: base.path)) ?? [])
        if !present.isEmpty {
            var best: (name: String, date: Date)?
            for name in legacy() where name != key && present.contains(name) {
                let db = base.appendingPathComponent(name).appendingPathComponent("state.db")
                guard let date = (try? fm.attributesOfItem(atPath: db.path))?[.modificationDate] as? Date else { continue }
                if best == nil || date > best!.date { best = (name, date) }
            }
            if let best {
                // Without a database the current directory only holds bookkeeping of a
                // preparation that never completed.
                if fm.fileExists(atPath: dir.path) { try fm.removeItem(at: dir) }
                try fm.moveItem(at: base.appendingPathComponent(best.name), to: dir)
            }
        }
        try fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// The state directory of folder's mirror for this account, adopting legacy state.
    static func stateDirectory(in base: URL, folder: URL, server: String, token: String) throws -> URL {
        let id = try identity(of: folder)
        let key = stateKey(server: server, token: token, volume: id.volume, inode: id.inode)
        return try locateState(in: base, key: key) {
            ((try? legacyVolumes(of: folder)) ?? []).map { stateKey(server: server, token: token, volume: $0, inode: id.inode) }
        }
    }
}
