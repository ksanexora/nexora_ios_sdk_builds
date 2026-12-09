# Client integration: Live Activities

## One SDK package, two target dependencies

Use `https://github.com/ksanexora/nexora_ios_sdk_builds.git`, version **0.0.41** or newer. Version 0.0.41 is a packaging update: the host uses the exact 0.0.40 runtime binary and checksum, with SDK-owned shared/schema/widget sources now supplied as package products. There is no need to copy template files into a client app.

| Xcode target | Product |
| --- | --- |
| Main app | `NexoraSDK` |
| Widget extension only | `NexoraLiveActivityWidgets` |

Do not add the widget product or the separately published shared product to the main app: the binary already contains its internal runtime/shared code. WidgetKit runs the widget in a separate process. The notification service extension retains its existing SDK dependency and implementation. This release does not publish a new CocoaPods version or a public standalone runtime binary product; source-based integrations remain described in LIVE_ACTIVITY_TEAM_TESTING.md.

## Minimal client setup

Apple requires a WidgetKit extension embedded in the client's app and `NSSupportsLiveActivities = true` in the host Info.plist. Nexora supplies every template, ActivityKit schema, Lock Screen/Dynamic Island layout, Arabic presentation and runtime token observer. The client supplies a small extension entry point:

```swift
import SwiftUI
import WidgetKit
import NexoraLiveActivityWidgets

@main
struct NexoraLiveActivityBundle: WidgetBundle {
    var body: some Widget { NexoraLiveActivityWidget() }
}
```

If the client already has a widget extension, add `NexoraLiveActivityWidget()` to that existing WidgetBundle instead of adding another `@main` or replacing existing widgets. Link the product there. No per-template code is required.

Keep the existing SDK configure call, add the optional `liveActivityBaseURLString`, and pass the same client ID, project ID and SDK project key as before. Keep ordinary APNs forwarding through `Nexora.shared.setDeviceToken(...)` and Firebase forwarding unchanged. Never add p8 files or server command keys to the app. Remote push-to-start requires iOS 17.2+. The extension targets iOS 16.2+.

## Optional one-time setup helper

Download this SDK distribution or use its checkout under Xcode's SourcePackages/checkouts. First upgrade its package reference to 0.0.41+. The helper uses the `xcodeproj` Ruby gem (already supplied by many CocoaPods installations); install it with `gem install xcodeproj` if needed. Manual Xcode setup above requires no helper dependency.

```bash
ruby /path/to/nexora_ios_sdk_builds/scripts/setup-live-activity.rb \
  --project /path/to/YourApp.xcodeproj \
  --target YourApp
```

The helper adds the small entry point, a WidgetKit target, embedding, product linking and the host flag. It does not copy rendering/template/runtime files or change SDK configure calls, event payloads, APNs token forwarding, Firebase or notification service code. It refuses to repurpose a non-WidgetKit extension or overwrite an unrelated existing folder. Repeated runs are safe.

To reuse an existing widget, add `--widget-target YourWidgets`; the helper preserves its source, and tells you to add `NexoraLiveActivityWidget()` once. If the host bundle identifier uses build variables, pass a concrete host ID with `--bundle-id com.example.app` when creating the new target. Review generated changes in version control before building.

App Groups are optional for text/progress templates. For a shared remote-poster cache add `--app-group group.example.app`. Also enable that group for the app and widget in Apple's developer portal/provisioning profiles. The helper cannot configure your Apple account. Set `NexoraLiveActivityImageHosts` to explicitly allowed HTTPS image hosts in the host Info.plist; uncached or disallowed images use template placeholders. The host downloads and caches images; the widget does not make arbitrary network requests.

## Dev acceptance test

1. Open the app workspace, review the signing team/bundle ID and widget embedding, then run it on a supported device/simulator. Existing clients continue to configure their own analytics endpoint and SDK credentials.
2. Confirm current-installation `device` and `push_to_start` registrations in the tenant database. An ordinary notification token alone does not prove Live Activity registration. Do not log raw tokens.
3. Trigger a fresh `order_placed` through the existing analytics event schema and an enabled dashboard rule for the same client/project. No custom `live_activity_device_id` field is required.
4. Confirm APNs start accepted, visible Lock Screen/Dynamic Island UI and activity-specific update-token registration. Then issue update/end using the activity key from that start and increasing revisions.
5. Check MySQL journey, ClickHouse analytics, normal event/session tracking and ordinary push notifications. APNs acceptance alone does not prove delivery or rendering; validate visually on a compatible device before production rollout.

All existing templates are selected by backend `template_id` and content state. New native template layouts require an SDK update and app release; changing supported template content does not.
