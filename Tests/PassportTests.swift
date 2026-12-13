import Foundation
import XCTest
@testable import Passport

final class PassportTests: XCTestCase {
    private let text = Data([0x02, 0x65, 0x6e])
    private let coffee = Data("explore:v1:harbor-roast".utf8)

    func testBothReadersUseTheStationFormat() {
        for (id, expected) in [("harbor-roast", Venue.harborRoast), ("clay-room", .clayRoom), ("night-garden", .nightGarden)] {
            let bytes = Data("explore:v1:\(id)".utf8)
            XCTAssertEqual(CheckIn.bluetooth(bytes).venue, expected)
            XCTAssertEqual(CheckIn.ndefText(text + bytes).venue, expected)
        }
    }

    func testRejectsUnexpectedDataWithoutChangingCollection() {
        var passport = Passport()
        for invalid in [
            Data(), Data([0xff]), coffee + Data([0]), coffee + Data([10]),
            Data("explore:v1:unknown".utf8), Data("explore:v2:clay-room".utf8),
            Data("explore:v1:Clay-Room".utf8), Data("https://example.org".utf8),
            Data(repeating: 0x61, count: 1024)
        ] {
            XCTAssertEqual(passport.accept(.bluetooth(invalid)), .unknown)
            XCTAssertEqual(passport.accept(.ndefText(text + invalid)), .unknown)
        }
        XCTAssertTrue(passport.collected.isEmpty)
    }

    func testRejectsIncorrectNDEFHeader() {
        for prefix in [Data(), Data([2]), Data([0x82, 0x65, 0x6e]), Data([2, 0x66, 0x72])] {
            XCTAssertNil(CheckIn.ndefText(prefix + coffee).venue)
        }
    }

    func testDuplicatesAcrossTransportsAndRestart() {
        var passport = Passport()
        XCTAssertEqual(passport.accept(.bluetooth(coffee)), .added(.harborRoast))
        XCTAssertEqual(passport.accept(.ndefText(text + coffee)), .duplicate(.harborRoast))
        var restored = Passport(savedIDs: passport.savedIDs + ["unknown", "harbor-roast"])
        XCTAssertEqual(restored.accept(.bluetooth(coffee)), .duplicate(.harborRoast))
        XCTAssertEqual(restored.accept(.bluetooth(Venue.clayRoom.payload)), .added(.clayRoom))
        XCTAssertEqual(restored.savedIDs, ["clay-room", "harbor-roast"])
    }
}
