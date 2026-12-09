import Foundation

public struct NexoraActivityContentState: Codable, Hashable {
    public var orderStage: String?
    public var eventTitle: String?
    public var eventKind: String?
    public var venue: String?
    public var imagePosition: String?
    public var bookingDeadline: Double?
    public var statusText: String?
    public var subtitle: String?
    public var stepIndex: Int?
    public var stepTotal: Int?
    public var progress: Double?
    public var etaTimestamp: Double?
    public var driverName: String?
    public var localeTag: String?
    public var homeTeam: String?
    public var awayTeam: String?
    public var homeScore: Int?
    public var awayScore: Int?
    public var matchMinute: Int?
    public var flightNumber: String?
    public var departure: String?
    public var arrival: String?
    public var gate: String?
    public var queuePosition: Int?
    public var imageKeys: [String: String]?
    public var localizedStrings: [String: String]?
    public var custom: [String: String]?
    public var revision: Int64?

    public init(orderStage: String? = nil,
                eventTitle: String? = nil,
                eventKind: String? = nil,
                venue: String? = nil,
                imagePosition: String? = nil,
                bookingDeadline: Double? = nil,
                statusText: String? = nil,
                subtitle: String? = nil,
                stepIndex: Int? = nil,
                stepTotal: Int? = nil,
                progress: Double? = nil,
                etaTimestamp: Double? = nil,
                driverName: String? = nil,
                localeTag: String? = nil,
                homeTeam: String? = nil,
                awayTeam: String? = nil,
                homeScore: Int? = nil,
                awayScore: Int? = nil,
                matchMinute: Int? = nil,
                flightNumber: String? = nil,
                departure: String? = nil,
                arrival: String? = nil,
                gate: String? = nil,
                queuePosition: Int? = nil,
                imageKeys: [String: String]? = nil,
                localizedStrings: [String: String]? = nil,
                custom: [String: String]? = nil,
                revision: Int64? = nil) {
        self.orderStage = orderStage
        self.eventTitle = eventTitle
        self.eventKind = eventKind
        self.venue = venue
        self.imagePosition = imagePosition
        self.bookingDeadline = bookingDeadline
        self.statusText = statusText
        self.subtitle = subtitle
        self.stepIndex = stepIndex
        self.stepTotal = stepTotal
        self.progress = progress
        self.etaTimestamp = etaTimestamp
        self.driverName = driverName
        self.localeTag = localeTag
        self.homeTeam = homeTeam
        self.awayTeam = awayTeam
        self.homeScore = homeScore
        self.awayScore = awayScore
        self.matchMinute = matchMinute
        self.flightNumber = flightNumber
        self.departure = departure
        self.arrival = arrival
        self.gate = gate
        self.queuePosition = queuePosition
        self.imageKeys = imageKeys
        self.localizedStrings = localizedStrings
        self.custom = custom
        self.revision = revision
    }
    enum CodingKeys: String, CodingKey {
        case orderStage = "order_stage"
        case eventTitle = "event_title"
        case eventKind = "event_kind"
        case venue = "venue"
        case imagePosition = "image_position"
        case bookingDeadline = "booking_deadline"
        case statusText = "status_text"
        case subtitle = "subtitle"
        case stepIndex = "step_index"
        case stepTotal = "step_total"
        case progress = "progress"
        case etaTimestamp = "eta_timestamp"
        case driverName = "driver_name"
        case localeTag = "locale_tag"
        case homeTeam = "home_team"
        case awayTeam = "away_team"
        case homeScore = "home_score"
        case awayScore = "away_score"
        case matchMinute = "match_minute"
        case flightNumber = "flight_number"
        case departure = "departure"
        case arrival = "arrival"
        case gate = "gate"
        case queuePosition = "queue_position"
        case imageKeys = "image_keys"
        case localizedStrings = "localized_strings"
        case custom = "custom"
        case revision = "revision"
    }
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        orderStage = try? c.decode(String.self, forKey: .orderStage)
        eventTitle = try? c.decode(String.self, forKey: .eventTitle)
        eventKind = try? c.decode(String.self, forKey: .eventKind)
        venue = try? c.decode(String.self, forKey: .venue)
        imagePosition = try? c.decode(String.self, forKey: .imagePosition)
        bookingDeadline = try? c.decode(Double.self, forKey: .bookingDeadline)
        statusText = try? c.decode(String.self, forKey: .statusText)
        subtitle = try? c.decode(String.self, forKey: .subtitle)
        stepIndex = try? c.decode(Int.self, forKey: .stepIndex)
        stepTotal = try? c.decode(Int.self, forKey: .stepTotal)
        progress = try? c.decode(Double.self, forKey: .progress)
        etaTimestamp = try? c.decode(Double.self, forKey: .etaTimestamp)
        driverName = try? c.decode(String.self, forKey: .driverName)
        localeTag = try? c.decode(String.self, forKey: .localeTag)
        homeTeam = try? c.decode(String.self, forKey: .homeTeam)
        awayTeam = try? c.decode(String.self, forKey: .awayTeam)
        homeScore = try? c.decode(Int.self, forKey: .homeScore)
        awayScore = try? c.decode(Int.self, forKey: .awayScore)
        matchMinute = try? c.decode(Int.self, forKey: .matchMinute)
        flightNumber = try? c.decode(String.self, forKey: .flightNumber)
        departure = try? c.decode(String.self, forKey: .departure)
        arrival = try? c.decode(String.self, forKey: .arrival)
        gate = try? c.decode(String.self, forKey: .gate)
        queuePosition = try? c.decode(Int.self, forKey: .queuePosition)
        imageKeys = try? c.decode([String: String].self, forKey: .imageKeys)
        localizedStrings = try? c.decode([String: String].self, forKey: .localizedStrings)
        custom = try? c.decode([String: String].self, forKey: .custom)
        revision = try? c.decode(Int64.self, forKey: .revision)
    }
}
