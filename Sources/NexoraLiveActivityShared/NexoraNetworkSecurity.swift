import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum NexoraNetworkSecurity {
    public static func widgetURL(_ text: String?, registeredSchemes: [String]) -> URL? {
        guard let text, let url = URL(string: text), let scheme = url.scheme?.lowercased(),
              url.user == nil, url.password == nil else { return nil }
        if scheme == "https" { return url.host?.isEmpty == false ? url : nil }
        let forbidden = ["http", "file", "data", "javascript", "tel", "sms", "mailto", "facetime"]
        guard !forbidden.contains(scheme), registeredSchemes.map({ $0.lowercased() }).contains(scheme) else { return nil }
        return url
    }
    public static func isValidAPIBaseURL(_ url: URL) -> Bool {
        guard let host = url.host, !host.isEmpty, url.user == nil, url.password == nil,
              url.query == nil, url.fragment == nil else { return false }
        let scheme = url.scheme?.lowercased()
        let address = host.trimmingCharacters(in: CharacterSet(charactersIn: "[]")).lowercased()
        return scheme == "https" || (scheme == "http" && ["localhost", "127.0.0.1", "::1"].contains(address))
    }

    // Authenticated POSTs must not forward credentials or change method/body on
    // redirects. Configure the final HTTPS endpoint instead.
    public static func authenticatedSession(requestTimeout: TimeInterval = 30,
                                            resourceTimeout: TimeInterval = 45) -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = requestTimeout
        config.timeoutIntervalForResource = resourceTimeout
        config.httpShouldSetCookies = false
        config.urlCredentialStorage = nil
        return URLSession(configuration: config, delegate: NexoraNoAuthenticatedRedirects(), delegateQueue: nil)
    }
}

final class NexoraNoAuthenticatedRedirects: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        completionHandler(nil)
    }
}
