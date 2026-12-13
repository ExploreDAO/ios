import Foundation

enum Venue: String, CaseIterable, Identifiable {
    case harborRoast = "harbor-roast"
    case clayRoom = "clay-room"
    case nightGarden = "night-garden"

    var id: String { rawValue }
    var payload: Data { Data("explore:v1:\(id)".utf8) }

    var name: String {
        switch self {
        case .harborRoast: "Harbor Roast"
        case .clayRoom: "Clay Room"
        case .nightGarden: "Night Garden"
        }
    }

    var activity: String {
        switch self {
        case .harborRoast: "Taste two coffees side by side"
        case .clayRoom: "Throw your first bowl"
        case .nightGarden: "Walk the gardens after dark"
        }
    }

    var story: String {
        switch self {
        case .harborRoast: "Taste two roasts side by side. Tell the barista which cup tastes sweeter before they reveal the beans."
        case .clayRoom: "Sit down at the wheel. Center a lump of clay, open it with your thumbs and pull up the sides of your first bowl."
        case .nightGarden: "Join the dusk walk. Follow the scent of the evening flowers to the last stop and see what opens after sunset."
        }
    }

    var instructions: String {
        switch self {
        case .harborRoast: "Tap the NFC tag at the tasting counter."
        case .clayRoom: "Press the station button at the studio and read its Bluetooth signal."
        case .nightGarden: "Read the Bluetooth station at the end of the walk after shining a flashlight on its sensor."
        }
    }

    var sample: CheckIn {
        switch self {
        case .harborRoast: .ndefText(Data([0x02, 0x65, 0x6e]) + payload)
        case .clayRoom, .nightGarden: .bluetooth(payload)
        }
    }

    var collectible: String {
        switch self {
        case .harborRoast: "First Pour"
        case .clayRoom: "Off the Wheel"
        case .nightGarden: "After Bloom"
        }
    }
}

enum CheckIn: Equatable {
    case bluetooth(Data)
    case ndefText(Data) // The complete NDEF Text payload, including status and language.

    enum Transport: String {
        case nfc = "NFC"
        case ble = "BLE"
    }

    var transport: Transport {
        switch self {
        case .ndefText: .nfc
        case .bluetooth: .ble
        }
    }

    var venue: Venue? {
        let bytes: Data
        switch self {
        case let .bluetooth(payload):
            bytes = payload
        case let .ndefText(payload):
            // The station writes one UTF-8 Text record with language code "en".
            guard payload.starts(with: [0x02, 0x65, 0x6e]) else { return nil }
            bytes = payload.dropFirst(3)
        }

        // Match the bytes exactly. Never trim a malformed suffix or open a tag URL.
        return Venue.allCases.first { $0.payload == bytes }
    }
}

struct Passport {
    private(set) var collected: Set<Venue>
    var savedIDs: [String] { collected.map(\.id).sorted() }

    init(savedIDs: [String] = []) {
        collected = Set(savedIDs.compactMap(Venue.init(rawValue:)))
    }

    enum Result: Equatable {
        case added(Venue)
        case duplicate(Venue)
        case unknown
    }

    mutating func accept(_ checkIn: CheckIn) -> Result {
        guard let venue = checkIn.venue else { return .unknown }
        return record(venue)
    }

    fileprivate mutating func record(_ venue: Venue) -> Result {
        return collected.insert(venue).inserted ? .added(venue) : .duplicate(venue)
    }
}

// The station identifies a stop. Saving requires two separate demo actions.
struct Visit {
    enum Screen: Hashable {
        case stop(Venue)
        case permission(Venue, CheckIn.Transport)
        case host(Venue)
        case preview(Venue)
        case passport
    }

    private(set) var screen: Screen?
    private(set) var passport: Passport

    init(savedIDs: [String] = []) {
        passport = Passport(savedIDs: savedIDs)
    }

    func collected(_ venue: Venue) -> Bool { passport.collected.contains(venue) }
    var remaining: [Venue] { Venue.allCases.filter { !collected($0) } }

    mutating func open(_ venue: Venue) {
        screen = collected(venue) ? .preview(venue) : .stop(venue)
    }

    mutating func checkIn(_ checkIn: CheckIn) -> Bool {
        guard case .stop(let selected) = screen, checkIn.venue == selected else { return false }
        screen = .permission(selected, checkIn.transport)
        return true
    }

    mutating func consent() {
        guard case .permission(let venue, _) = screen else { return }
        screen = .host(venue)
    }

    mutating func confirm() -> Bool {
        guard case .host(let venue) = screen,
              case .added = passport.record(venue) else { return false }
        screen = .preview(venue)
        return true
    }

    mutating func showPassport() { screen = .passport }
    mutating func close() { screen = nil }
}
