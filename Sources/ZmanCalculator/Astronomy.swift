import Foundation

private let degToRad = Double.pi / 180.0
private let radToDeg = 180.0 / Double.pi
private let secondsPerMinute = 60.0

private func toRadians(_ deg: Double) -> Double {
    deg * degToRad
}

private func toDegrees(_ rad: Double) -> Double {
    rad * radToDeg
}

private func normalizeDegrees(_ deg: Double) -> Double {
    let mod = deg.truncatingRemainder(dividingBy: 360.0)
    return mod < 0 ? mod + 360.0 : mod
}

public func validateCoordinates(latitude: Double, longitude: Double) throws {
    if !latitude.isFinite || latitude < -90.0 || latitude > 90.0 {
        throw ZmanCalculatorError.invalidLatitude(latitude)
    }
    if !longitude.isFinite || longitude < -180.0 || longitude > 180.0 {
        throw ZmanCalculatorError.invalidLongitude(longitude)
    }
}

public func julianDay(year: Int, month: Int, day: Int) -> Double {
    var y = year
    var m = month
    if m <= 2 {
        y -= 1
        m += 12
    }
    let a = Int(floor(Double(y) / 100.0))
    let b = 2 - a + Int(floor(Double(a) / 4.0))
    return floor(365.25 * Double(y + 4716))
        + floor(30.6001 * Double(m + 1))
        + Double(day + b)
        - 1524.5
}

public func solarDeclinationAndEot(jd: Double) -> (declinationDeg: Double, equationOfTimeMin: Double) {
    let t = (jd - 2_451_545.0) / 36_525.0
    let l0 = normalizeDegrees(280.46646 + t * (36_000.76983 + 0.0003032 * t))
    let m = 357.52911 + t * (35_999.05029 - 0.0001537 * t)
    let mRad = toRadians(m)
    let e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t)

    let eqCenter =
        sin(mRad) * (1.914602 - t * (0.004817 + 0.000014 * t))
        + sin(2.0 * mRad) * (0.019993 - 0.000101 * t)
        + sin(3.0 * mRad) * 0.000289
    let sunTrueLong = l0 + eqCenter
    let omegaRad = toRadians(125.04 - 1934.136 * t)
    let lambdaApp = sunTrueLong - 0.00569 - 0.00478 * sin(omegaRad)

    let meanObliq =
        23.0 + (26.0 + (21.448 - t * (46.815 + t * (0.00059 - t * 0.001813))) / 60.0) / 60.0
    let obliqRad = toRadians(meanObliq + 0.00256 * cos(omegaRad))

    let declinationDeg = toDegrees(asin(sin(obliqRad) * sin(toRadians(lambdaApp))))

    let y = pow(tan(obliqRad / 2.0), 2.0)
    let l0Rad = toRadians(l0)
    let equationOfTimeMin =
        4.0 * toDegrees(
            y * sin(2.0 * l0Rad)
                - 2.0 * e * sin(mRad)
                + 4.0 * e * y * sin(mRad) * cos(2.0 * l0Rad)
                - 0.5 * y * y * sin(4.0 * l0Rad)
                - 1.25 * e * e * sin(2.0 * mRad)
        )

    return (declinationDeg, equationOfTimeMin)
}

public func addDaysToCalendarDate(_ date: CalendarDate, deltaDays: Int) -> CalendarDate {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = TimeZone(secondsFromGMT: 0)!
    let start = gregorian.date(from: DateComponents(year: date.year, month: date.month, day: date.day))!
    let shifted = gregorian.date(byAdding: .day, value: deltaDays, to: start)!
    let comps = gregorian.dateComponents([.year, .month, .day], from: shifted)
    return CalendarDate(year: comps.year!, month: comps.month!, day: comps.day!)
}

public func solarEventUtc(
    date: CalendarDate,
    latitude: Double,
    longitude: Double,
    depressionDeg: Double,
    isSunrise: Bool
) throws -> Date? {
    try validateCoordinates(latitude: latitude, longitude: longitude)
    let jd0 = julianDay(year: date.year, month: date.month, day: date.day)
    var tMin = (isSunrise ? 360.0 : 1080.0) - 4.0 * longitude
    let zenithRad = toRadians(90.0 + depressionDeg)
    let latRad = toRadians(latitude)
    let cosLat = cos(latRad)
    let tanLat = tan(latRad)

    for _ in 0..<5 {
        let (declinationDeg, equationOfTimeMin) = solarDeclinationAndEot(jd: jd0 + tMin / 1440.0)
        let declRad = toRadians(declinationDeg)
        let denom = cosLat * cos(declRad)
        if denom == 0.0 {
            return nil
        }
        let cosHa = cos(zenithRad) / denom - tanLat * tan(declRad)
        if cosHa > 1.0 || cosHa < -1.0 {
            return nil
        }
        let haDeg = toDegrees(acos(cosHa))
        tMin = 720.0 - 4.0 * (longitude + (isSunrise ? haDeg : -haDeg)) - equationOfTimeMin
    }

    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = TimeZone(secondsFromGMT: 0)!
    let dayStart = gregorian.date(from: DateComponents(year: date.year, month: date.month, day: date.day))!
    return dayStart.addingTimeInterval(tMin * secondsPerMinute)
}
