import Foundation
public enum NexoraActivityTemplate: String, CaseIterable, Codable {
    case foodOrder = "food_order", orderTracker = "order_tracker", deliveryETA = "delivery_eta"
    case serviceBooking = "service_booking", ride, score, flight, queue, countdown
    case genericProgress = "generic_progress", ticketBooking = "ticket_booking"
    public var symbol: String {
        switch self {
        case .ticketBooking: return "ticket.fill"
        case .foodOrder: return "takeoutbag.and.cup.and.straw.fill"
        case .orderTracker: return "shippingbox.fill"
        case .deliveryETA: return "truck.box.fill"
        case .serviceBooking: return "calendar.badge.clock"
        case .ride: return "car.fill"
        case .score: return "sportscourt.fill"
        case .flight: return "airplane"
        case .queue: return "person.3.fill"
        case .countdown: return "timer"
        case .genericProgress: return "chart.bar.fill"
        }
    }
}
