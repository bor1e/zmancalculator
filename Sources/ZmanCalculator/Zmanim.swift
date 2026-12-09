import Foundation

public let defaultCandleLightingMinutes = 18

public enum PresetCities {
    public static let nuremberg = ZmanLocation(
        latitude: 49.4521,
        longitude: 11.0767,
        timezone: "Europe/Berlin",
        name: "Nuremberg, Germany",
        candleLightingMinutes: 18
    )
    public static let berlin = ZmanLocation(
        latitude: 52.5167,
        longitude: 13.41,
        timezone: "Europe/Berlin",
        name: "Berlin, Germany",
        candleLightingMinutes: 18
    )
    public static let vienna = ZmanLocation(
        latitude: 48.2082,
        longitude: 16.3738,
        timezone: "Europe/Vienna",
        name: "Vienna, Austria",
        candleLightingMinutes: 18
    )
    public static let munich = ZmanLocation(
        latitude: 48.1351,
        longitude: 11.582,
        timezone: "Europe/Berlin",
        name: "Munich, Germany",
        candleLightingMinutes: 18
    )
    public static let frankfurt = ZmanLocation(
        latitude: 50.1109,
        longitude: 8.6821,
        timezone: "Europe/Berlin",
        name: "Frankfurt, Germany",
        candleLightingMinutes: 18
    )
    public static let zurich = ZmanLocation(
        latitude: 47.3769,
        longitude: 8.5417,
        timezone: "Europe/Zurich",
        name: "Zurich, Switzerland",
        candleLightingMinutes: 18
    )
    public static let jerusalem = ZmanLocation(
        latitude: 31.7683,
        longitude: 35.2137,
        timezone: "Asia/Jerusalem",
        name: "Jerusalem, Israel",
        candleLightingMinutes: 40
    )
    public static let newYork = ZmanLocation(
        latitude: 40.7128,
        longitude: -74.006,
        timezone: "America/New_York",
        name: "New York, NY",
        candleLightingMinutes: 18
    )
}

private func resolveLocation(_ location: ZmanLocation, options: ZmanimOptions?) throws -> ResolvedLocation {
    try validateCoordinates(latitude: location.latitude, longitude: location.longitude)
    _ = try resolveTimeZone(location.timezone)
    let minutes = options?.candleLightingMinutes
        ?? location.candleLightingMinutes
        ?? defaultCandleLightingMinutes
    if minutes < 0 {
        throw ZmanCalculatorError.invalidCandleLightingMinutes(Double(minutes))
    }
    let resolvedName = location.name
        ?? String(format: "%.4f, %.4f", location.latitude, location.longitude)
    return ResolvedLocation(
        name: resolvedName,
        latitude: location.latitude,
        longitude: location.longitude,
        timezone: location.timezone,
        candleLightingMinutes: minutes
    )
}

private func addSeconds(_ base: Date?, _ offsetSeconds: Double?) -> Date? {
    guard let base, let offsetSeconds else { return nil }
    return base.addingTimeInterval(offsetSeconds)
}

private func midpoint(_ start: Date?, _ end: Date?) -> Date? {
    guard let start, let end else { return nil }
    return Date(timeIntervalSince1970: (start.timeIntervalSince1970 + end.timeIntervalSince1970) / 2.0)
}

public func calculateZmanim(
    date: CalendarDate,
    location: ZmanLocation,
    options: ZmanimOptions? = nil
) throws -> ZmanimResult {
    let validDate = try validateCalendarDate(date)
    let resolved = try resolveLocation(location, options: options)
    let lat = resolved.latitude
    let lon = resolved.longitude

    let hanetz = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 0.833, isSunrise: true)
    let shkiah = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 0.833, isSunrise: false)
    let hanetzAmiti = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 1.583, isSunrise: true)
    let shkiahAmitis = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 1.583, isSunrise: false)

    let shaahZmanitSeconds: Double? =
        if let hanetzAmiti, let shkiahAmitis {
            (shkiahAmitis.timeIntervalSince1970 - hanetzAmiti.timeIntervalSince1970) / 12.0
        } else {
            nil
        }

    let chatzotHayom = addSeconds(hanetzAmiti, shaahZmanitSeconds.map { 6.0 * $0 })

    var alotHashachar = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 16.9, isSunrise: true)
    var alotUsedMidnightFallback = false
    if alotHashachar == nil, let chatzotHayom {
        alotHashachar = chatzotHayom.addingTimeInterval(-12.0 * 3600.0)
        alotUsedMidnightFallback = true
    }

    let misheyakir = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 10.2, isSunrise: true)
    let tzeitHakochavim = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 6.0, isSunrise: false)
    let shabbatEnds = try solarEventUtc(date: validDate, latitude: lat, longitude: lon, depressionDeg: 8.5, isSunrise: false)

    let nextDay = addDaysToCalendarDate(validDate, deltaDays: 1)
    let nextHanetzAmiti = try solarEventUtc(date: nextDay, latitude: lat, longitude: lon, depressionDeg: 1.583, isSunrise: true)

    let exact = ZmanimExactTimes(
        alotHashachar: alotHashachar,
        misheyakir: misheyakir,
        hanetz: hanetz,
        hanetzAmiti: hanetzAmiti,
        sofZmanShema: addSeconds(hanetzAmiti, shaahZmanitSeconds.map { 3.0 * $0 }),
        sofZmanTefillah: addSeconds(hanetzAmiti, shaahZmanitSeconds.map { 4.0 * $0 }),
        sofZmanBiurChametz: addSeconds(hanetzAmiti, shaahZmanitSeconds.map { 5.0 * $0 }),
        chatzotHayom: chatzotHayom,
        minchahGedolah: addSeconds(hanetzAmiti, shaahZmanitSeconds.map { 6.5 * $0 }),
        minchahKetanah: addSeconds(shkiahAmitis, shaahZmanitSeconds.map { -2.5 * $0 }),
        plagHaminchah: addSeconds(shkiahAmitis, shaahZmanitSeconds.map { -1.25 * $0 }),
        candleLighting: addSeconds(shkiah, -Double(resolved.candleLightingMinutes) * 60.0),
        shkiah: shkiah,
        shkiahAmitis: shkiahAmitis,
        tzeitHakochavim: tzeitHakochavim,
        shabbatEnds: shabbatEnds,
        chatzotHalailah: midpoint(shkiahAmitis, nextHanetzAmiti)
    )

    let rounded = ZmanimTimes(
        alotHashachar: roundToMinute(exact.alotHashachar, mode: chabadRoundingRules[.alotHashachar]!),
        misheyakir: roundToMinute(exact.misheyakir, mode: chabadRoundingRules[.misheyakir]!),
        hanetz: roundToMinute(exact.hanetz, mode: chabadRoundingRules[.hanetz]!),
        sofZmanShema: roundToMinute(exact.sofZmanShema, mode: chabadRoundingRules[.sofZmanShema]!),
        sofZmanTefillah: roundToMinute(exact.sofZmanTefillah, mode: chabadRoundingRules[.sofZmanTefillah]!),
        sofZmanBiurChametz: roundToMinute(exact.sofZmanBiurChametz, mode: chabadRoundingRules[.sofZmanBiurChametz]!),
        chatzotHayom: roundToMinute(exact.chatzotHayom, mode: chabadRoundingRules[.chatzotHayom]!),
        minchahGedolah: roundToMinute(exact.minchahGedolah, mode: chabadRoundingRules[.minchahGedolah]!),
        minchahKetanah: roundToMinute(exact.minchahKetanah, mode: chabadRoundingRules[.minchahKetanah]!),
        plagHaminchah: roundToMinute(exact.plagHaminchah, mode: chabadRoundingRules[.plagHaminchah]!),
        candleLighting: roundToMinute(exact.candleLighting, mode: chabadRoundingRules[.candleLighting]!),
        shkiah: roundToMinute(exact.shkiah, mode: chabadRoundingRules[.shkiah]!),
        tzeitHakochavim: roundToMinute(exact.tzeitHakochavim, mode: chabadRoundingRules[.tzeitHakochavim]!),
        shabbatEnds: roundToMinute(exact.shabbatEnds, mode: chabadRoundingRules[.shabbatEnds]!),
        chatzotHalailah: roundToMinute(exact.chatzotHalailah, mode: chabadRoundingRules[.chatzotHalailah]!)
    )

    return ZmanimResult(
        date: validDate,
        location: resolved,
        exact: exact,
        rounded: rounded,
        shaahZmanitSeconds: shaahZmanitSeconds,
        alotUsedMidnightFallback: alotUsedMidnightFallback
    )
}

public func calculateZmanim(
    isoDate: String,
    location: ZmanLocation,
    options: ZmanimOptions? = nil
) throws -> ZmanimResult {
    try calculateZmanim(date: try resolveCalendarDate(isoDate), location: location, options: options)
}

public func calculateZmanim(
    date: Date,
    location: ZmanLocation,
    options: ZmanimOptions? = nil
) throws -> ZmanimResult {
    let calDate = try resolveCalendarDate(date, timezone: location.timezone)
    return try calculateZmanim(date: calDate, location: location, options: options)
}

public func calculateCandleLighting(
    date: CalendarDate,
    location: ZmanLocation,
    options: ZmanimOptions? = nil
) throws -> CandleLightingResult {
    let zmanim = try calculateZmanim(date: date, location: location, options: options)
    let tz = zmanim.location.timezone
    return CandleLightingResult(
        date: zmanim.date,
        location: zmanim.location,
        offsetMinutes: zmanim.location.candleLightingMinutes,
        candleLighting: zmanim.rounded.candleLighting,
        candleLightingExact: zmanim.exact.candleLighting,
        shkiah: zmanim.rounded.shkiah,
        shkiahExact: zmanim.exact.shkiah,
        shabbatEnds: zmanim.rounded.shabbatEnds,
        shabbatEndsExact: zmanim.exact.shabbatEnds,
        plagHaminchah: zmanim.rounded.plagHaminchah,
        formatted: CandleLightingFormatted(
            candleLighting12h: formatTime12h(zmanim.rounded.candleLighting, timezone: tz),
            candleLighting24h: formatTime24h(zmanim.rounded.candleLighting, timezone: tz),
            shkiah12h: formatTime12h(zmanim.rounded.shkiah, timezone: tz),
            shkiah24h: formatTime24h(zmanim.rounded.shkiah, timezone: tz),
            shabbatEnds12h: formatTime12h(zmanim.rounded.shabbatEnds, timezone: tz),
            shabbatEnds24h: formatTime24h(zmanim.rounded.shabbatEnds, timezone: tz)
        )
    )
}

public func calculateCandleLighting(
    isoDate: String,
    location: ZmanLocation,
    options: ZmanimOptions? = nil
) throws -> CandleLightingResult {
    try calculateCandleLighting(date: try resolveCalendarDate(isoDate), location: location, options: options)
}

public func calculateCandleLighting(
    date: Date,
    location: ZmanLocation,
    options: ZmanimOptions? = nil
) throws -> CandleLightingResult {
    let calDate = try resolveCalendarDate(date, timezone: location.timezone)
    return try calculateCandleLighting(date: calDate, location: location, options: options)
}
