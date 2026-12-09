import Foundation
import XCTest
@testable import ZmanCalculator

private struct TestVectors: Decodable {
    struct LocationDTO: Decodable {
        let name: String
        let latitude: Double
        let longitude: Double
        let timezone: String
        let candleLightingMinutes: Int?

        var asZmanLocation: ZmanLocation {
            ZmanLocation(
                latitude: latitude,
                longitude: longitude,
                timezone: timezone,
                name: name,
                candleLightingMinutes: candleLightingMinutes
            )
        }
    }

    struct HebrewDateDTO: Decodable {
        let year: Int
        let month: Int
        let day: Int
        let monthName: String
    }

    struct ChabadScreenshotCase: Decodable {
        let label: String
        let location: LocationDTO
        let date: String
        let expectedHebrewDate: HebrewDateDTO
        let expectedAlotFallback: Bool
        let expectedShaahSec: Double
        let expectedTimes: [String: String]
        let expectedChanukahDay: Int?
        let expectedChanukahLights: Int?
        let expectedChanukahRelation: String?
        let expectedChanukahTime12h: String?
        let expectedChanukahEarliest12h: String?
        let expectedCandleLighting12h: String?
    }

    struct CandleLightingCase: Decodable {
        let label: String
        let location: LocationDTO
        let date: String
        let overrideMinutes: Int?
        let expectedOffsetMinutes: Int
        let expectedCandleLighting12h: String
        let expectedCandleLighting24h: String
        let expectedShkiah12h: String
        let expectedShabbatEnds12h: String
        let expectedShabbatEnds24h: String
    }

    struct JewishEventCase: Decodable {
        let label: String
        let date: String
        let inIsrael: Bool
        let location: LocationDTO
        let expectedIsShabbat: Bool
        let expectedYomTovId: String?
        let expectedEveningOccasion: String?
        let expectedEveningTiming: String?
        let expectedFromPreExistingFlame: Bool?
        let expectedEndsName: String?
        let expectedChanukahLights: Int?
    }

    struct FastDayCase: Decodable {
        let label: String
        let date: String
        let location: LocationDTO
        let expectedFastId: String?
        let expectedIsMajorFast: Bool?
        let expectedPostponedOrAdvanced: Bool?
        let expectedBeginsBasis: String?
        let expectedEndsBasis: String?
        let expectedEveningFastBeginsId: String?
    }

    struct EdgeCases: Decodable {
        struct DstTransition: Decodable {
            let date: String
            let expectedHanetz24h: String
        }
        struct RolloverLocation: Decodable {
            let name: String
            let latitude: Double
            let longitude: Double
            let timezone: String
            let date: String
        }
        let dstTransitions: [DstTransition]
        let utcDateRollovers: [RolloverLocation]
        let polarNight: RolloverLocation
    }

    let chabadScreenshots: [ChabadScreenshotCase]
    let candleLightingCases: [CandleLightingCase]
    let jewishEventCases: [JewishEventCase]
    let fastDayCases: [FastDayCase]
    let edgeCases: EdgeCases
}

final class ZmanCalculatorTests: XCTestCase {
    private func loadVectors() throws -> TestVectors {
        let testFileUrl = URL(fileURLWithPath: #filePath)
        let repoRoot = testFileUrl
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let specUrl = repoRoot.appendingPathComponent("spec").appendingPathComponent("test-vectors.json")
        let data = try Data(contentsOf: specUrl)
        return try JSONDecoder().decode(TestVectors.self, from: data)
    }

    func testChabadScreenshots() throws {
        let vectors = try loadVectors()
        for tc in vectors.chabadScreenshots {
            let info = try getJewishDayInfo(isoDate: tc.date, location: tc.location.asZmanLocation)
            XCTAssertEqual(info.hebrewDate.year, tc.expectedHebrewDate.year, tc.label)
            XCTAssertEqual(info.hebrewDate.month.rawValue, tc.expectedHebrewDate.month, tc.label)
            XCTAssertEqual(info.hebrewDate.day, tc.expectedHebrewDate.day, tc.label)
            XCTAssertEqual(info.hebrewDate.monthName, tc.expectedHebrewDate.monthName, tc.label)
            XCTAssertEqual(info.zmanim.alotUsedMidnightFallback, tc.expectedAlotFallback, tc.label)

            let shaahSec = try XCTUnwrap(info.zmanim.shaahZmanitSeconds, tc.label)
            XCTAssertLessThanOrEqual(abs(shaahSec - tc.expectedShaahSec), 1.5, tc.label)

            for (keyRaw, expected) in tc.expectedTimes {
                let key = try XCTUnwrap(ZmanKey(rawValue: keyRaw), keyRaw)
                let actual = formatTime12h(info.zmanim.rounded[key], timezone: info.zmanim.location.timezone)
                XCTAssertEqual(actual, expected, "\(tc.label).\(keyRaw)")
            }

            XCTAssertEqual(info.chanukahDay, tc.expectedChanukahDay, tc.label)
            if let expectedLights = tc.expectedChanukahLights {
                let chanukah = try XCTUnwrap(info.chanukahLighting, tc.label)
                XCTAssertEqual(chanukah.lights, expectedLights, tc.label)
                XCTAssertEqual(chanukah.relation.rawValue, tc.expectedChanukahRelation, tc.label)
                XCTAssertEqual(chanukah.formatted12h, tc.expectedChanukahTime12h, tc.label)
                XCTAssertEqual(chanukah.earliestFormatted12h, tc.expectedChanukahEarliest12h, tc.label)
            } else {
                XCTAssertNil(info.chanukahLighting, tc.label)
            }

            XCTAssertEqual(info.eveningCandleLighting?.formatted12h, tc.expectedCandleLighting12h, tc.label)
        }
    }

    func testCandleLightingCases() throws {
        let vectors = try loadVectors()
        for tc in vectors.candleLightingCases {
            let opts = tc.overrideMinutes.map { ZmanimOptions(candleLightingMinutes: $0) }
            let res = try calculateCandleLighting(isoDate: tc.date, location: tc.location.asZmanLocation, options: opts)
            XCTAssertEqual(res.offsetMinutes, tc.expectedOffsetMinutes, tc.label)
            XCTAssertEqual(res.formatted.candleLighting12h, tc.expectedCandleLighting12h, tc.label)
            XCTAssertEqual(res.formatted.candleLighting24h, tc.expectedCandleLighting24h, tc.label)
            XCTAssertEqual(res.formatted.shkiah12h, tc.expectedShkiah12h, tc.label)
            XCTAssertEqual(res.formatted.shabbatEnds12h, tc.expectedShabbatEnds12h, tc.label)
            XCTAssertEqual(res.formatted.shabbatEnds24h, tc.expectedShabbatEnds24h, tc.label)
        }
    }

    func testJewishEventCases() throws {
        let vectors = try loadVectors()
        for tc in vectors.jewishEventCases {
            let info = try getJewishDayInfo(
                isoDate: tc.date,
                location: tc.location.asZmanLocation,
                options: JewishDayOptions(inIsrael: tc.inIsrael)
            )
            XCTAssertEqual(info.isShabbat, tc.expectedIsShabbat, tc.label)
            XCTAssertEqual(info.yomTov?.id.rawValue, tc.expectedYomTovId, tc.label)
            XCTAssertEqual(info.eveningCandleLighting?.occasion.rawValue, tc.expectedEveningOccasion, tc.label)
            XCTAssertEqual(info.eveningCandleLighting?.timing.rawValue, tc.expectedEveningTiming, tc.label)
            XCTAssertEqual(info.eveningCandleLighting?.fromPreExistingFlame, tc.expectedFromPreExistingFlame, tc.label)
            XCTAssertEqual(info.shabbatOrYomTovEnds?.endingName, tc.expectedEndsName, tc.label)
            XCTAssertEqual(info.chanukahLighting?.lights, tc.expectedChanukahLights, tc.label)
        }
    }

    func testFastDayCases() throws {
        let vectors = try loadVectors()
        for tc in vectors.fastDayCases {
            let info = try getJewishDayInfo(isoDate: tc.date, location: tc.location.asZmanLocation)
            XCTAssertEqual(info.fast?.id.rawValue, tc.expectedFastId, tc.label)
            XCTAssertEqual(info.fast?.isMajorFast, tc.expectedIsMajorFast, tc.label)
            XCTAssertEqual(info.fast?.isPostponedOrAdvanced, tc.expectedPostponedOrAdvanced, tc.label)
            XCTAssertEqual(info.fast?.beginsBasis.rawValue, tc.expectedBeginsBasis, tc.label)
            XCTAssertEqual(info.fast?.endsBasis.rawValue, tc.expectedEndsBasis, tc.label)
            XCTAssertEqual(info.eveningFastBegins?.id.rawValue, tc.expectedEveningFastBeginsId, tc.label)
        }
    }

    func testEdgeCasesAndRounding() throws {
        let vectors = try loadVectors()
        for dt in vectors.edgeCases.dstTransitions {
            let info = try getJewishDayInfo(isoDate: dt.date, location: PresetCities.berlin)
            XCTAssertEqual(formatTime24h(info.zmanim.rounded.hanetz, timezone: "Europe/Berlin"), dt.expectedHanetz24h)
        }

        for loc in vectors.edgeCases.utcDateRollovers {
            let zLoc = ZmanLocation(latitude: loc.latitude, longitude: loc.longitude, timezone: loc.timezone, name: loc.name)
            let info = try getJewishDayInfo(isoDate: loc.date, location: zLoc)
            let hanetz = try XCTUnwrap(info.zmanim.rounded.hanetz)
            let shkiah = try XCTUnwrap(info.zmanim.rounded.shkiah)
            XCTAssertGreaterThan(shkiah.timeIntervalSince1970, hanetz.timeIntervalSince1970)
        }

        let p = vectors.edgeCases.polarNight
        let pLoc = ZmanLocation(latitude: p.latitude, longitude: p.longitude, timezone: p.timezone, name: p.name)
        let polar = try getJewishDayInfo(isoDate: p.date, location: pLoc)
        XCTAssertNil(polar.zmanim.rounded.hanetz)
        XCTAssertNil(polar.zmanim.rounded.shkiah)
        XCTAssertEqual(formatTime12h(polar.zmanim.rounded.hanetz, timezone: p.timezone), "N/A")

        // Rounding half-up parity check
        let t29 = Date(timeIntervalSince1970: 1_796_799_540.0 + 29.999)
        let t30 = Date(timeIntervalSince1970: 1_796_799_540.0 + 30.0)
        XCTAssertEqual(roundToMinute(t29, mode: .nearest)?.timeIntervalSince1970, 1_796_799_540.0)
        XCTAssertEqual(roundToMinute(t30, mode: .nearest)?.timeIntervalSince1970, 1_796_799_600.0)
    }
}
