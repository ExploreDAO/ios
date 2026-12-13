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
        case .harborRoast: "Try a coffee tasting. Compare two origins and pick a favorite with the barista."
        case .clayRoom: "Join your first pottery class. Shape a little bowl to take home after firing."
        case .nightGarden: "Take an evening walk with the garden guide and find a flower that opens at dusk."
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
        return collected.insert(venue).inserted ? .added(venue) : .duplicate(venue)
    }
}
