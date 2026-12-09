#if os(iOS) && canImport(UIKit)
import Foundation
import UIKit
import CryptoKit
import ImageIO

/// Host app downloads; widgets read local thumbnails. Both targets use the same App Group.
public enum NexoraActivityImageCache {
    private static let ttl: TimeInterval = 7 * 24 * 3600
    private static func file(for key: String) -> URL? {
        guard let group = Bundle.main.object(forInfoDictionaryKey: "NexoraLiveActivityAppGroup") as? String,
              let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) else { return nil }
        let hash = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return root.appendingPathComponent("nexora-posters", isDirectory: true).appendingPathComponent(hash + ".png")
    }
    private static func fresh(_ file: URL) -> Bool {
        guard let date = try? file.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate else { return false }
        return Date().timeIntervalSince(date) < ttl
    }
    public static func image(for key: String) -> UIImage? {
        if !key.contains("://") { return UIImage(named: key) }
        guard let file = file(for: key), fresh(file), let bytes = try? Data(contentsOf: file) else { return nil }
        return UIImage(data: bytes)
    }
    @available(iOS 16.1, *)
    public static func prepare(_ key: String) async -> Bool { await PosterDownloads.shared.prepare(key) }

    @available(iOS 16.1, *)
    fileprivate static func download(_ key: String) async -> Bool {
        guard let url = URL(string: key), url.scheme == "https", url.user == nil, url.password == nil,
              let host = url.host?.lowercased(),
              let hosts = Bundle.main.object(forInfoDictionaryKey: "NexoraLiveActivityImageHosts") as? [String],
              hosts.map({ $0.lowercased() }).contains(host), let file = file(for: key) else { return false }
        if fresh(file) { return false }
        let config = URLSessionConfiguration.ephemeral
        config.httpShouldSetCookies = false; config.urlCredentialStorage = nil
        config.timeoutIntervalForRequest = 8; config.timeoutIntervalForResource = 12
        let session = URLSession(configuration: config, delegate: NoPosterRedirects(), delegateQueue: nil)
        defer { session.invalidateAndCancel() }
        do {
            let (stream, response) = try await session.bytes(from: url)
            guard let http = response as? HTTPURLResponse, http.statusCode == 200,
                  response.expectedContentLength <= 1_048_576,
                  ["image/png", "image/jpeg", "image/webp"].contains(response.mimeType ?? "") else { return false }
            var bytes = Data()
            for try await byte in stream {
                guard !Task.isCancelled, bytes.count < 1_048_576 else { return false }; bytes.append(byte)
            }
            guard let source = CGImageSourceCreateWithData(bytes as CFData, nil),
                  let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
                  let width = properties[kCGImagePropertyPixelWidth] as? NSNumber,
                  let height = properties[kCGImagePropertyPixelHeight] as? NSNumber,
                  width.intValue > 0, height.intValue > 0, width.intValue <= 4096, height.intValue <= 4096,
                  let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                    kCGImageSourceCreateThumbnailFromImageAlways: true,
                    kCGImageSourceCreateThumbnailWithTransform: true,
                    kCGImageSourceThumbnailMaxPixelSize: 240,
                    kCGImageSourceShouldCacheImmediately: true
                  ] as CFDictionary), let png = UIImage(cgImage: thumbnail).pngData() else { return false }
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try png.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            var excluded = file; var values = URLResourceValues(); values.isExcludedFromBackup = true
            try excluded.setResourceValues(values)
            trimCache(folder: file.deletingLastPathComponent(), preserving: file)
            return true
        } catch { return false }
    }
    private static func trimCache(folder: URL, preserving: URL) {
        guard let urls = try? FileManager.default.contentsOfDirectory(at: folder,
            includingPropertiesForKeys: [.fileSizeKey, .contentModificationDateKey]) else { return }
        let files = urls.filter { $0.pathExtension == "png" }.sorted {
            let a = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            let b = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            return a < b
        }
        var total = files.reduce(0) { $0 + ((try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
        var count = files.count
        for file in files where file != preserving {
            if !fresh(file) || total > 10_485_760 || count > 100 {
                let size = (try? file.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                if (try? FileManager.default.removeItem(at: file)) != nil { total -= size; count -= 1 }
            }
        }
    }
}
@available(iOS 16.1, *)
private actor PosterDownloads {
    static let shared = PosterDownloads()
    private var tasks: [String: Task<Bool, Never>] = [:]
    func prepare(_ key: String) async -> Bool {
        if let existing = tasks[key] { return await existing.value }
        guard tasks.count < 8 else { return false }
        let task = Task { await NexoraActivityImageCache.download(key) }
        tasks[key] = task
        let result = await task.value; tasks.removeValue(forKey: key)
        return result
    }
}
private final class NoPosterRedirects: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) { completionHandler(nil) }
}
#endif
