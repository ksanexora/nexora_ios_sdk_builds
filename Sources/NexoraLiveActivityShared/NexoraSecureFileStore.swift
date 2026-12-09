import Foundation
import CryptoKit
import Security

/// App-container encrypted storage; keys never leave the device Keychain.
/// Calls execute on a utility queue. The injected key provider is for tests.
@available(iOS 13.0, macOS 10.15, *)
public final class NexoraSecureFileStore: @unchecked Sendable {
    public enum StoreError: Error { case keyUnavailable, invalidKey, oversized, invalidEnvelope }
    private let file: URL
    private let context: Data
    private let keyProvider: () throws -> Data
    private let queue = DispatchQueue(label: "com.nexora.secure-store", qos: .utility)
    private let limit: Int
    private static let magic = Data("NXSEC1".utf8)

    public convenience init(file: URL, scope: String, maxBytes: Int = 10_485_760) {
        self.init(file: file, scope: scope, maxBytes: maxBytes, keyProvider: { try Self.deviceKey(account: scope) })
    }

    init(file: URL, scope: String, maxBytes: Int, keyProvider: @escaping () throws -> Data) {
        self.file = file; self.context = Data((scope + "|" + file.lastPathComponent).utf8)
        self.limit = maxBytes; self.keyProvider = keyProvider
    }

    public func load(migrating legacy: URL? = nil) async throws -> Data? {
        try await withCheckedThrowingContinuation { continuation in
            queue.async { continuation.resume(with: Result { try self.loadOnQueue(migrating: legacy) }) }
        }
    }

    public func save(_ data: Data) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            queue.async { continuation.resume(with: Result { try self.saveOnQueue(data) }) }
        }
    }

    public func loadSynchronously() throws -> Data? { try queue.sync { try loadOnQueue(migrating: nil) } }
    public func saveSynchronously(_ data: Data) throws { try queue.sync { try saveOnQueue(data) } }

    private func key() throws -> SymmetricKey {
        let bytes = try keyProvider()
        guard bytes.count == 32 else { throw StoreError.invalidKey }
        return SymmetricKey(data: bytes)
    }

    private func loadOnQueue(migrating legacy: URL?) throws -> Data? {
        if FileManager.default.fileExists(atPath: file.path) {
            let size = try file.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
            guard size <= limit + 128 else { throw StoreError.oversized }
            let bytes = try Data(contentsOf: file)
            guard bytes.starts(with: Self.magic) else { throw StoreError.invalidEnvelope }
            let box = try AES.GCM.SealedBox(combined: Data(bytes.dropFirst(Self.magic.count)))
            let plaintext = try AES.GCM.open(box, using: key(), authenticating: context)
            guard plaintext.count <= limit else { throw StoreError.oversized }
            // Only discard the old queue once the encrypted copy was readable.
            if let legacy, legacy.standardizedFileURL != file.standardizedFileURL,
               FileManager.default.fileExists(atPath: legacy.path) { try FileManager.default.removeItem(at: legacy) }
            return plaintext
        }
        guard let legacy, FileManager.default.fileExists(atPath: legacy.path) else { return nil }
        let size = try legacy.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
        guard size <= limit else { throw StoreError.oversized }
        let plaintext = try Data(contentsOf: legacy)
        try saveOnQueue(plaintext)
        try FileManager.default.removeItem(at: legacy)
        return plaintext
    }

    private func saveOnQueue(_ plaintext: Data) throws {
        guard plaintext.count <= limit else { throw StoreError.oversized }
        let box = try AES.GCM.seal(plaintext, using: key(), authenticating: context)
        guard let combined = box.combined else { throw StoreError.invalidEnvelope }
        let folder = file.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var excluded = file; var values = URLResourceValues(); values.isExcludedFromBackup = true
        let bytes = Self.magic + combined
        #if os(iOS)
        try bytes.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        #else
        try bytes.write(to: file, options: [.atomic])
        #endif
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
        try excluded.setResourceValues(values)
    }

    private static func deviceKey(account: String) throws -> Data {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.nexora.sdk.secure-storage.v1", kSecAttrAccount as String: account,
            kSecAttrSynchronizable as String: false]
        var read = query; read[kSecReturnData as String] = true; read[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(read as CFDictionary, &result)
        if status == errSecSuccess, let bytes = result as? Data { return bytes }
        guard status == errSecItemNotFound else { throw StoreError.keyUnavailable }
        var bytes = Data(count: 32)
        guard bytes.withUnsafeMutableBytes({ SecRandomCopyBytes(kSecRandomDefault, 32, $0.baseAddress!) }) == errSecSuccess else { throw StoreError.keyUnavailable }
        var insert = query; insert[kSecValueData as String] = bytes
        insert[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let added = SecItemAdd(insert as CFDictionary, nil)
        if added == errSecSuccess { return bytes }
        if added == errSecDuplicateItem {
            var existing: CFTypeRef?
            if SecItemCopyMatching(read as CFDictionary, &existing) == errSecSuccess, let saved = existing as? Data { return saved }
        }
        throw StoreError.keyUnavailable
    }
}
