import Foundation
public enum NexoraActivitySamples {

    public static let foodStages = ["ordered", "preparing", "partner_assigned", "on_the_way", "delivered"]
    public static func foodOrder(stage: String, arabic: Bool) -> NexoraActivityContentState {
        let index = foodStages.firstIndex(of: stage) ?? 0
        return .init(orderStage: foodStages[index], subtitle: arabic ? "طلب #NX1042" : "Order #NX1042", progress: Double(index)/4,
                     driverName: index >= 2 ? (arabic ? "سامي" : "Sam") : nil, localeTag: arabic ? "ar":"en", revision: Int64(index+1))
    }
    public static func ticket(kind: String, arabic: Bool, imagePosition: String) -> NexoraActivityContentState {
        let names = ["movie":("Journey to the Stars","رحلة إلى النجوم"),"match":("Al Nassr vs Al Hilal","النصر ضد الهلال"),"event":("Nexora Music Night","ليلة نيكسورا الموسيقية")]
        let name = names[kind] ?? names["event"]!
        return .init(eventTitle: arabic ? name.1:name.0, eventKind: kind, venue: arabic ? "الرياض · بوابة ٢":"Riyadh · Gate 2", imagePosition: imagePosition,
                     bookingDeadline: Date().addingTimeInterval(kind == "match" ? 600:300).timeIntervalSince1970, localeTag: arabic ? "ar":"en",
                     imageKeys:["poster":"nexora_" + kind + "_poster"], revision:1)
    }
    public static func state(for template: NexoraActivityTemplate, arabic: Bool) -> NexoraActivityContentState {
        if template == .foodOrder { return foodOrder(stage: "preparing", arabic: arabic) }
        if template == .ticketBooking { return ticket(kind: "movie", arabic: arabic, imagePosition: "right") }
        let titles: [NexoraActivityTemplate: (String, String)] = [
            .ticketBooking: ("Complete your booking", "أكمل حجزك"),
            .foodOrder: ("Your meal is being prepared", "جاري تحضير طلبك"),
            .orderTracker: ("Order packed", "تم تجهيز طلبك"),
            .deliveryETA: ("Your delivery is on the way", "طلبك في الطريق"),
            .serviceBooking: ("Technician arriving soon", "الفني سيصل قريباً"),
            .ride: ("Your driver is arriving", "السائق في الطريق إليك"),
            .score: ("Second half", "الشوط الثاني"),
            .flight: ("Boarding now", "بدأ الصعود إلى الطائرة"),
            .queue: ("Your turn is approaching", "اقترب دورك"),
            .countdown: ("Booking begins soon", "موعدك سيبدأ قريباً"),
            .genericProgress: ("In progress", "قيد التنفيذ")]
        let title = titles[template]!
        return .init(orderStage: template == .foodOrder ? "preparing" : nil,
                     eventTitle: template == .ticketBooking ? (arabic ? "رحلة إلى النجوم" : "Journey to the Stars") : nil,
                     eventKind: template == .ticketBooking ? "movie" : nil,
                     venue: template == .ticketBooking ? (arabic ? "سينما الرياض · قاعة ٣" : "Riyadh Cinema · Screen 3") : nil,
                     imagePosition: "right",
                     bookingDeadline: template == .ticketBooking ? Date().addingTimeInterval(300).timeIntervalSince1970 : nil,
                     statusText: arabic ? title.1 : title.0,
                     subtitle: arabic ? "آخر تحديث منذ لحظات" : "Updated just now",
                     stepIndex: 2, stepTotal: 4, progress: 0.5,
                     etaTimestamp: Date().addingTimeInterval(1200).timeIntervalSince1970,
                     driverName: arabic ? "سامي" : "Sam", localeTag: arabic ? "ar" : "en",
                     homeTeam: arabic ? "النصر" : "Al Nassr", awayTeam: arabic ? "الهلال" : "Al Hilal",
                     homeScore: 2, awayScore: 1, matchMinute: 68,
                     flightNumber: "NX 204", departure: "RUH", arrival: "DXB", gate: "B12", queuePosition: 3, imageKeys: template == .ticketBooking ? ["poster":"nexora_movie_poster"] : nil, revision: 1)
    }
}
