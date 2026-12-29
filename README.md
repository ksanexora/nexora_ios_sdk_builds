# Nexora iOS SDK

Add this repository to Xcode using Swift Package Manager, exact version **0.0.55**.

- Main app: link **NexoraSDK** as before.
- Widget extension: link **NexoraLiveActivityWidgets**.
- Keep only the small WidgetBundle entry point in the client app. Templates, ActivityKit schema, Arabic presentation and Dynamic Island rendering are delivered by this SDK package.

[Minimal client setup and optional setup helper](docs/LIVE_ACTIVITY_CLIENT_INTEGRATION.md)

## 0.0.55: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.54: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.53: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.51: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.50: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.49: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.48: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.47: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.46: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.45: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.44: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.43: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.42: Runtime binary update

Updates the precompiled `NexoraSDK.xcframework` binary and checksum for Swift Package Manager and CocoaPods while keeping the SDK-owned Live Activity shared and widget products.

## 0.0.41: Live Activity distribution update

This release retains the exact **0.0.40 binary runtime artifact and checksum**, preserving the existing SDK APIs, analytics, notification tracking and ordinary APNs/Firebase handling. It adds SDK-owned shared and widget products, resources and integration tooling. The binary's internal shared code is used by the main app; the separate shared/widget products run in the widget extension. Do not link a second shared/widget copy into the host app.

The small WidgetKit extension, its embedding/signing and host `NSSupportsLiveActivities` flag remain Apple requirements. The SDK handles token observation, registration and rendering. Optional App Groups support shared remote-poster caching.

`LIVE_ACTIVITY_DISTRIBUTION.json` records the source revision and hashes. Do not edit packaged templates here; regenerate using the source SDK's `scripts/prepare-live-activity-distribution.py` so the runtime and widget schema stay aligned. No new CocoaPods version or runtime XCFramework is published by this package update.
