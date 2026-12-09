#if os(iOS) && canImport(ActivityKit) && canImport(WidgetKit) && canImport(SwiftUI)
import ActivityKit
import WidgetKit
import SwiftUI
import NexoraLiveActivityShared

@available(iOS 16.1, *)
@available(iOSApplicationExtension 16.1, *)
public struct NexoraLiveActivityWidget: Widget {
    public init() {}
    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: NexoraActivityAttributes.self) { context in
            NexoraActivityPresentation(templateID: context.attributes.templateID, state: context.state,
                brandName: context.attributes.brandName, surface: .lockScreen, isStale: stale(context))
                .padding(14).activityBackgroundTint(Color(.systemBackground))
                .activitySystemActionForegroundColor(.primary)
                .widgetURL(safeURL(context.attributes.deepLink))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { part(context, .compactLeading) }
                DynamicIslandExpandedRegion(.trailing) { part(context, .compactTrailing) }
                DynamicIslandExpandedRegion(.bottom) { part(context, .expanded) }
            } compactLeading: { part(context, .compactLeading) }
              compactTrailing: { part(context, .compactTrailing) }
              minimal: { part(context, .minimal) }
              .widgetURL(safeURL(context.attributes.deepLink))
        }
    }
    private func part(_ c: ActivityViewContext<NexoraActivityAttributes>, _ surface: NexoraActivitySurface) -> some View {
        NexoraActivityPresentation(templateID: c.attributes.templateID, state: c.state,
            brandName: c.attributes.brandName, surface: surface, isStale: stale(c))
    }
    private func stale(_ context: ActivityViewContext<NexoraActivityAttributes>) -> Bool {
        if #available(iOS 16.2, *) { return context.isStale }
        return false
    }
    private func safeURL(_ text: String?) -> URL? {
        let parent = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
        let app = parent.pathExtension == "app" ? Bundle(url: parent) : Bundle.main
        let types = app?.object(forInfoDictionaryKey: "CFBundleURLTypes") as? [[String: Any]] ?? []
        let schemes = types.flatMap { $0["CFBundleURLSchemes"] as? [String] ?? [] }
        return NexoraNetworkSecurity.widgetURL(text, registeredSchemes: schemes)
    }
}
#endif
