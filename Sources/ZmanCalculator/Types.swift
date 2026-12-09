import Foundation

public enum ZmanCalculatorError: Error, Sendable, Equatable {
    case invalidLatitude(Double)
    case invalidLongitude(Double)
    case invalidTimezone(String)
    case invalidDateString(String)
    case invalidCalendarDate(year: Int, month: Int, day: Int)
    case invalidCandleLightingMinutes(Double)
    case invalidHebrewDate(year: Int, month: Int, day: Int)
}

public struct CalendarDate: Sendable, Equatable, Hashable {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }
}

public struct ZmanLocation: Sendable, Equatable {
    public let latitude: Double
    public let longitude: Double
    public let timezone: String
    public let name: String?
    public let candleLightingMinutes: Int?

    public init(
        latitude: Double,
        longitude: Double,
        timezone: String,
        name: String? = nil,
        candleLightingMinutes: Int? = nil
    ) {
        self.latitude = latitude
        self.longitude = longitude
        self.timezone = timezone
        self.name = name
        self.candleLightingMinutes = candleLightingMinutes
    }
}

public struct ResolvedLocation: Sendable, Equatable {
    public let name: String
    public let latitude: Double
    public let longitude: Double
    public let timezone: String
    public let candleLightingMinutes: Int
}

public enum RoundingMode: String, Sendable, Equatable {
    case floor
    case ceil
    case nearest
}

public struct ZmanimOptions: Sendable, Equatable {
    public let candleLightingMinutes: Int?

    public init(candleLightingMinutes: Int? = nil) {
        self.candleLightingMinutes = candleLightingMinutes
    }
}

public enum ZmanKey: String, CaseIterable, Sendable, Equatable {
    case alotHashachar
    case misheyakir
    case hanetz
    case sofZmanShema
    case sofZmanTefillah
    case sofZmanBiurChametz
    case chatzotHayom
    case minchahGedolah
    case minchahKetanah
    case plagHaminchah
    case candleLighting
    case shkiah
    case tzeitHakochavim
    case shabbatEnds
    case chatzotHalailah
}

public struct ZmanimTimes: Sendable, Equatable {
    public let alotHashachar: Date?
    public let misheyakir: Date?
    public let hanetz: Date?
    public let sofZmanShema: Date?
    public let sofZmanTefillah: Date?
    public let sofZmanBiurChametz: Date?
    public let chatzotHayom: Date?
    public let minchahGedolah: Date?
    public let minchahKetanah: Date?
    public let plagHaminchah: Date?
    public let candleLighting: Date?
    public let shkiah: Date?
    public let tzeitHakochavim: Date?
    public let shabbatEnds: Date?
    public let chatzotHalailah: Date?

    public subscript(key: ZmanKey) -> Date? {
        switch key {
        case .alotHashachar: return alotHashachar
        case .misheyakir: return misheyakir
        case .hanetz: return hanetz
        case .sofZmanShema: return sofZmanShema
        case .sofZmanTefillah: return sofZmanTefillah
        case .sofZmanBiurChametz: return sofZmanBiurChametz
        case .chatzotHayom: return chatzotHayom
        case .minchahGedolah: return minchahGedolah
        case .minchahKetanah: return minchahKetanah
        case .plagHaminchah: return plagHaminchah
        case .candleLighting: return candleLighting
        case .shkiah: return shkiah
        case .tzeitHakochavim: return tzeitHakochavim
        case .shabbatEnds: return shabbatEnds
        case .chatzotHalailah: return chatzotHalailah
        }
    }
}

public struct ZmanimExactTimes: Sendable, Equatable {
    public let alotHashachar: Date?
    public let misheyakir: Date?
    public let hanetz: Date?
    public let hanetzAmiti: Date?
    public let sofZmanShema: Date?
    public let sofZmanTefillah: Date?
    public let sofZmanBiurChametz: Date?
    public let chatzotHayom: Date?
    public let minchahGedolah: Date?
    public let minchahKetanah: Date?
    public let plagHaminchah: Date?
    public let candleLighting: Date?
    public let shkiah: Date?
    public let shkiahAmitis: Date?
    public let tzeitHakochavim: Date?
    public let shabbatEnds: Date?
    public let chatzotHalailah: Date?
}

public struct ZmanimResult: Sendable, Equatable {
    public let date: CalendarDate
    public let location: ResolvedLocation
    public let exact: ZmanimExactTimes
    public let rounded: ZmanimTimes
    public let shaahZmanitSeconds: Double?
    public let alotUsedMidnightFallback: Bool
}

public struct CandleLightingFormatted: Sendable, Equatable {
    public let candleLighting12h: String
    public let candleLighting24h: String
    public let shkiah12h: String
    public let shkiah24h: String
    public let shabbatEnds12h: String
    public let shabbatEnds24h: String
}

public struct CandleLightingResult: Sendable, Equatable {
    public let date: CalendarDate
    public let location: ResolvedLocation
    public let offsetMinutes: Int
    public let candleLighting: Date?
    public let candleLightingExact: Date?
    public let shkiah: Date?
    public let shkiahExact: Date?
    public let shabbatEnds: Date?
    public let shabbatEndsExact: Date?
    public let plagHaminchah: Date?
    public let formatted: CandleLightingFormatted
}

/// Biblical Hebrew month numbering (1 = Nisan .. 7 = Tishrei .. 12 = Adar / Adar I, 13 = Adar II).
public enum HebrewMonth: Int, CaseIterable, Sendable, Equatable {
    case nisan = 1
    case iyar = 2
    case sivan = 3
    case tammuz = 4
    case av = 5
    case elul = 6
    case tishrei = 7
    case cheshvan = 8
    case kislev = 9
    case tevet = 10
    case shevat = 11
    case adar = 12
    case adarII = 13
}

public struct HebrewDate: Sendable, Equatable {
    public let year: Int
    public let month: HebrewMonth
    public let day: Int
    public let monthName: String
    public let isLeapYear: Bool
}

public enum HolidayId: String, Sendable, Equatable {
    case roshHashanah1 = "rosh_hashanah_1"
    case roshHashanah2 = "rosh_hashanah_2"
    case yomKippur = "yom_kippur"
    case sukkot1 = "sukkot_1"
    case sukkot2 = "sukkot_2"
    case sheminiAtzeret = "shemini_atzeret"
    case simchatTorah = "simchat_torah"
    case pesach1 = "pesach_1"
    case pesach2 = "pesach_2"
    public typealias RawValue = String
    case pesach7 = "pesach_7"
    case pesach8 = "pesach_8"
    case shavuot1 = "shavuot_1"
    case shavuot2 = "shavuot_2"
}

public struct YomTovInfo: Sendable, Equatable {
    public let id: HolidayId
    public let name: String
}

public enum FastId: String, Sendable, Equatable {
    case tzomGedaliah = "tzom_gedaliah"
    case yomKippur = "yom_kippur"
    case asarahBtevet = "asarah_btevet"
    case taanitEsther = "taanit_esther"
    case shivahAsarBtammuz = "shivah_asar_btammuz"
    case tishaBav = "tisha_bav"
}

public struct JewishDayOptions: Sendable, Equatable {
    public let inIsrael: Bool
    public let candleLightingMinutes: Int?

    public init(inIsrael: Bool = false, candleLightingMinutes: Int? = nil) {
        self.inIsrael = inIsrael
        self.candleLightingMinutes = candleLightingMinutes
    }
}

public enum CandleLightingOccasion: String, Sendable, Equatable {
    case shabbat
    case yomTov = "yom_tov"
    case shabbatYomTov = "shabbat_yom_tov"
    case yomKippur = "yom_kippur"
}

public enum CandleLightingTiming: String, Sendable, Equatable {
    case beforeShkiah
    case afterNightfall
}

public enum LightingRelation: String, Sendable, Equatable {
    case at
    case after
    case before
}

public struct EveningCandleLighting: Sendable, Equatable {
    public let occasion: CandleLightingOccasion
    public let occasionName: String
    public let timing: CandleLightingTiming
    public let relation: LightingRelation
    public let fromPreExistingFlame: Bool
    public let offsetMinutes: Int?
    public let time: Date?
    public let exact: Date?
    public let formatted12h: String
    public let formatted24h: String
}

public struct ShabbatOrYomTovEnds: Sendable, Equatable {
    public let endingName: String
    public let time: Date?
    public let exact: Date?
    public let formatted12h: String
    public let formatted24h: String
}

public enum ChanukahBasis: String, Sendable, Equatable {
    case shkiah
    case candleLighting
    case shabbatEnds
}

public struct ChanukahLighting: Sendable, Equatable {
    public let lights: Int
    public let basis: ChanukahBasis
    public let relation: LightingRelation
    public let time: Date?
    public let exact: Date?
    public let formatted12h: String
    public let formatted24h: String
    public let earliestTime: Date?
    public let earliestFormatted12h: String?
    public let earliestFormatted24h: String?
}

public enum FastBeginsBasis: String, Sendable, Equatable {
    case alotHashachar
    case shkiah
    case candleLighting
}

public enum FastEndsBasis: String, Sendable, Equatable {
    case tzeitHakochavim
    case shabbatEnds
}

public struct FastDayInfo: Sendable, Equatable {
    public let id: FastId
    public let name: String
    public let isMajorFast: Bool
    public let isPostponedOrAdvanced: Bool
    public let beginsOnPreviousEvening: Bool
    public let beginsDate: CalendarDate
    public let beginsBasis: FastBeginsBasis
    public let begins: Date?
    public let beginsExact: Date?
    public let beginsFormatted12h: String
    public let beginsFormatted24h: String
    public let endsDate: CalendarDate
    public let endsBasis: FastEndsBasis
    public let ends: Date?
    public let endsExact: Date?
    public let endsFormatted12h: String
    public let endsFormatted24h: String
}

public struct DaySummaryResult: Sendable, Equatable {
    public let date: CalendarDate
    public let dayOfWeek: Int
    public let hebrewDate: HebrewDate
    public let inIsrael: Bool
    public let zmanim: ZmanimResult
    public let isShabbat: Bool
    public let yomTov: YomTovInfo?
    public let chanukahDay: Int?
    public let eveningCandleLighting: EveningCandleLighting?
    public let shabbatOrYomTovEnds: ShabbatOrYomTovEnds?
    public let chanukahLighting: ChanukahLighting?
    public let fast: FastDayInfo?
    public let eveningFastBegins: FastDayInfo?
}
