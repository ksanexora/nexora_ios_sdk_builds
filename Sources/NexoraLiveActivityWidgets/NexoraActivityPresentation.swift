#if os(iOS) && canImport(SwiftUI)
import SwiftUI
import UIKit
import NexoraLiveActivityShared

public enum NexoraActivitySurface: String, CaseIterable { case lockScreen, expanded, compactLeading, compactTrailing, minimal }

@available(iOS 16.1, *)
@available(iOSApplicationExtension 16.1, *)
public struct NexoraActivityPresentation: View {
    public let templateID: String
    public let state: NexoraActivityContentState
    public let brandName: String?
    public let surface: NexoraActivitySurface
    public let isStale: Bool
    public init(templateID: String, state: NexoraActivityContentState, brandName: String? = nil,
                surface: NexoraActivitySurface = .lockScreen, isStale: Bool = false) {
        self.templateID = templateID; self.state = state; self.brandName = brandName
        self.surface = surface; self.isStale = isStale
    }
    private var template: NexoraActivityTemplate { .init(rawValue: templateID) ?? .genericProgress }
    private var arabic: Bool { (state.localeTag ?? Locale.current.identifier).hasPrefix("ar") }
    private var rtl: Bool { ["ar", "he", "fa", "ur"].contains(String((state.localeTag ?? Locale.current.identifier).prefix(2))) }
    private func label(_ key: String, _ english: String, _ ar: String) -> String { state.localizedStrings?[key] ?? (arabic ? ar : english) }
    public var body: some View {
        content
            .environment(\.locale, Locale(identifier: state.localeTag ?? Locale.current.identifier))
            .environment(\.layoutDirection, rtl ? .rightToLeft : .leftToRight)
            .accessibilityElement(children: .combine)
    }
    @ViewBuilder private var content: some View {
        switch surface {
        case .compactLeading:
            if template == .ticketBooking { poster(width: 22, height: 28) }
            else { Image(systemName: foodSymbol).foregroundStyle(.tint) }
        case .compactTrailing:
            if template == .ticketBooking { bookingTimer.font(.caption2).frame(width: 46) }
            else if template == .score { scoreSummary.font(.caption).monospacedDigit() }
            else if template == .queue, let n = state.queuePosition { Text(n, format: .number).monospacedDigit() }
            else if let eta = state.etaTimestamp { Text(Date(timeIntervalSince1970: eta), style: .time).font(.caption).monospacedDigit() }
            else if let progress = state.progress { Text(min(1, max(0, progress)), format: .percent.precision(.fractionLength(0))).font(.caption) }
            else { Image(systemName: "ellipsis") }
        case .minimal:
            if template == .score { scoreSummary.font(.caption2).monospacedDigit().minimumScaleFactor(0.6) }
            else { Image(systemName: foodSymbol).foregroundStyle(.tint) }
        case .lockScreen, .expanded:
            VStack(alignment: .leading, spacing: 8) {
                if surface == .lockScreen {
                    HStack { Image(systemName: template.symbol).foregroundStyle(.tint); Text(brandName ?? label("brand", "Live update", "تحديث مباشر")).font(.caption.weight(.semibold)); Spacer()
                        if isStale { Text(label("stale", "Out of date", "بانتظار التحديث")).font(.caption2).foregroundStyle(.secondary) }
                    }
                }
                if template == .ticketBooking { bookingDetails }
                else if template == .score { scoreDetails }
                else {
                    Text(displayStatus).font(.headline).lineLimit(2)
                    if let subtitle = state.subtitle { Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(2) }
                    detail
                    if template == .foodOrder, state.orderStage != nil { foodStages }
                    if let p = state.progress, p.isFinite, state.orderStage == nil { GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.secondary.opacity(0.2))
                                Capsule().fill(Color.accentColor).frame(width: geo.size.width * min(1, max(0, p)))
                            }
                        }.frame(height: 4).accessibilityLabel(Text(p, format: .percent)) }
                    if let index = state.stepIndex, let total = state.stepTotal, total > 0, state.orderStage == nil {
                        HStack(spacing: 4) { Text(label("step", "Step", "الخطوة")); Text(min(max(0,index),total),format: .number); Text("/"); Text(total,format: .number) }.font(.caption2).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private let stages = ["ordered", "preparing", "partner_assigned", "on_the_way", "delivered"]
    private var stageIndex: Int { stages.firstIndex(of: state.orderStage ?? "") ?? 0 }
    private var foodSymbol: String {
        guard template == .foodOrder, state.orderStage != nil else { return template.symbol }
        return ["checkmark.circle.fill", "flame.fill", "person.crop.circle.badge.checkmark", "bicycle", "checkmark.seal.fill"][stageIndex]
    }
    private var displayStatus: String {
        if let text = state.statusText { return text }
        if template == .foodOrder, state.orderStage != nil {
            let en = ["Order received", "Preparing your food", "Delivery partner assigned", "Partner on the way", "Delivered"]
            let ar = ["تم استلام الطلب", "جاري تحضير الطعام", "تم تعيين مندوب التوصيل", "المندوب في الطريق", "تم التوصيل"]
            return label(state.orderStage!, en[stageIndex], ar[stageIndex])
        }
        return label("pending", "Waiting for an update", "بانتظار التحديث")
    }
    private var foodStages: some View {
        HStack(spacing: 4) {
            ForEach(0..<5) { index in
                VStack(spacing: 4) {
                    Image(systemName: ["checkmark.circle.fill", "flame.fill", "person.fill", "bicycle", "checkmark.seal.fill"][index])
                        .font(.caption).foregroundStyle(index <= stageIndex ? Color.accentColor : Color.secondary.opacity(0.4))
                    Capsule().fill(index <= stageIndex ? Color.accentColor : Color.secondary.opacity(0.2)).frame(height: 3)
                }.frame(maxWidth: .infinity)
            }
        }.accessibilityElement(children: .ignore).accessibilityLabel(label("order_stage", "Order stage", "مرحلة الطلب") + " \(stageIndex + 1)/5")
    }
    @ViewBuilder private var bookingTimer: some View {
        if let deadline = state.bookingDeadline, deadline > Date().timeIntervalSince1970 {
            Text(timerInterval: Date()...Date(timeIntervalSince1970: deadline), countsDown: true)
                .monospacedDigit().multilineTextAlignment(.trailing)
                .accessibilityLabel(label("time_left", "Time left to book", "الوقت المتبقي للحجز"))
        } else { Text("00:00").monospacedDigit() }
    }
    private var bookingDetails: some View {
        HStack(alignment: .center, spacing: 12) {
            if state.imagePosition == "left" { poster(width: surface == .expanded ? 52 : 64, height: surface == .expanded ? 72 : 88) }
            VStack(alignment: .leading, spacing: 5) {
                Text(state.eventTitle ?? label("event", "Your event", "فعاليتك")).font(.headline).lineLimit(2)
                if let venue = state.venue { Text(venue).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                Text(state.statusText ?? label("book_now", "Complete your booking", "أكمل حجزك")).font(.caption).lineLimit(1)
                HStack(spacing: 6) { Image(systemName: "timer"); bookingTimer.frame(width: 68) }
                    .font(.subheadline.bold()).foregroundStyle(Color.accentColor)
            }.frame(maxWidth: .infinity, alignment: .leading)
                .environment(\.layoutDirection, rtl ? .rightToLeft : .leftToRight)
            if state.imagePosition != "left" { poster(width: surface == .expanded ? 52 : 64, height: surface == .expanded ? 72 : 88) }
        }.environment(\.layoutDirection, .leftToRight)
    }
    @ViewBuilder private func poster(width: CGFloat, height: CGFloat) -> some View {
        if let image = posterImage {
            Image(uiImage: image).resizable().scaledToFill().frame(width: width, height: height).clipped().clipShape(RoundedRectangle(cornerRadius: 7)).accessibilityLabel(label("poster", "Event preview", "صورة الفعالية"))
        } else {
            Image(systemName: state.eventKind == "match" ? "sportscourt.fill" : (state.eventKind == "movie" ? "film.fill" : "ticket.fill"))
                .resizable().scaledToFit().padding(8).frame(width: width, height: height)
                .background(Color.accentColor.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 7))
        }
    }
    private var posterImage: UIImage? {
        guard let key = state.imageKeys?["poster"] else { return nil }
        if let image = NexoraActivityImageCache.image(for: key) { return image }
        #if SWIFT_PACKAGE
        return UIImage(named: key, in: .module, compatibleWith: nil)
        #else
        let owner = Bundle(for: NexoraWidgetResourceAnchor.self)
        let bundle = owner.url(forResource: "NexoraLiveActivityWidgets", withExtension: "bundle").flatMap(Bundle.init(url:)) ?? owner
        return UIImage(named: key, in: bundle, compatibleWith: nil)
        #endif
    }
    private var scoreSummary: some View { HStack(spacing: 3) { Text(state.homeScore ?? 0, format: .number); Text(":"); Text(state.awayScore ?? 0, format: .number) } }
    private var scoreDetails: some View {
        VStack(spacing: 6) {
            HStack {
                VStack { Text(state.homeTeam ?? label("home", "Home", "المضيف")).lineLimit(1); Text(state.homeScore ?? 0, format: .number).font(.title2.bold()) }
                Spacer()
                if let minute = state.matchMinute { HStack(spacing: 1) { Text(minute, format: .number); Text("′") }.font(.caption).foregroundStyle(.secondary) }
                else { Text("—").font(.caption).foregroundStyle(.secondary) }
                Spacer()
                VStack { Text(state.awayTeam ?? label("away", "Away", "الضيف")).lineLimit(1); Text(state.awayScore ?? 0, format: .number).font(.title2.bold()) }
            }
            Text(state.statusText ?? label("match", "Match update", "تحديث المباراة")).font(.caption).lineLimit(1)
        }
    }
    @ViewBuilder private var detail: some View {
        if template == .flight {
            HStack { Text(state.flightNumber ?? "—").bold(); Text("\(state.departure ?? "—") → \(state.arrival ?? "—")"); Spacer(); Text(label("gate", "Gate", "البوابة") + " " + (state.gate ?? "—")) }.font(.caption).environment(\.layoutDirection, .leftToRight)
        } else if template == .queue, let position = state.queuePosition {
            HStack { Text(label("position", "Queue position", "ترتيبك في الانتظار")); Text(position,format: .number).bold() }.font(.subheadline)
        } else {
            HStack {
                if [.foodOrder,.ride,.deliveryETA,.serviceBooking].contains(template), let driver = state.driverName { Label(driver, systemImage: "person.fill").lineLimit(1) }
                Spacer(minLength: 4)
                if let eta = state.etaTimestamp {
                    if template == .countdown {
                        let start = Date()
                        let end = Date(timeIntervalSince1970: max(eta, start.timeIntervalSince1970))
                        Text(timerInterval: start...end, countsDown: true).monospacedDigit()
                    } else { Text(label("eta", "ETA", "وقت الوصول")); Text(Date(timeIntervalSince1970: eta), style: .time).monospacedDigit() }
                }
            }.font(.caption)
        }
    }
}
private final class NexoraWidgetResourceAnchor {}
#endif
