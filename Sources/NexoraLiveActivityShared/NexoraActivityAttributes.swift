import Foundation
#if os(iOS) && canImport(ActivityKit)
import ActivityKit

@available(iOS 16.1, *)
public struct NexoraActivityAttributes: ActivityAttributes {
    public typealias ContentState = NexoraActivityContentState
    public var activityKey: String
    public var templateID: String
    public var bindingID: String
    public var brandName: String?
    public var deepLink: String?
    public var expiresAt: Double?
    enum CodingKeys: String, CodingKey {
        case activityKey = "activity_key", templateID = "template_id", bindingID = "binding_id"
        case brandName = "brand_name", deepLink = "deep_link", expiresAt = "expires_at"
    }
    public init(activityKey: String, templateID: String, bindingID: String = UUID().uuidString,
                brandName: String? = nil, deepLink: String? = nil, expiresAt: Double? = nil) {
        self.activityKey = activityKey; self.templateID = templateID; self.bindingID = bindingID
        self.brandName = brandName; self.deepLink = deepLink; self.expiresAt = expiresAt
    }
}
#endif
