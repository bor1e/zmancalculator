import Foundation

private let unixEpochRd = 719_163
private let hebrewEpochRd = -1_373_428

private let nonLeapMonthOrder: [HebrewMonth] = [
    .tishrei, .cheshvan, .kislev, .tevet, .shevat, .adar,
    .nisan, .iyar, .sivan, .tammuz, .av, .elul,
]
private let leapMonthOrder: [HebrewMonth] = [
    .tishrei, .cheshvan, .kislev, .tevet, .shevat, .adar, .adarII,
    .nisan, .iyar, .sivan, .tammuz, .av, .elul,
]

private func posMod(_ a: Int, _ m: Int) -> Int {
    let r = a % m
    return r < 0 ? r + m : r
}

private func floorDiv(_ a: Int, _ b: Int) -> Int {
    Int(floor(Double(a) / Double(b)))
}

public func isHebrewLeapYear(_ year: Int) -> Bool {
    posMod(7 * year + 1, 19) < 7
}

public func hebrewCalendarElapsedDays(_ year: Int) -> Int {
    let months = floorDiv(235 * year - 234, 19)
    let parts = 204 + 793 * posMod(months, 1080)
    let hours = 5 + 12 * months + 793 * floorDiv(months, 1080) + floorDiv(parts, 1080)
    var day = 1 + 29 * months + floorDiv(hours, 24)
    let conjParts = 1080 * posMod(hours, 24) + posMod(parts, 1080)

    if conjParts >= 19_440
        || (!isHebrewLeapYear(year) && posMod(day, 7) == 2 && conjParts >= 9_924)
        || (isHebrewLeapYear(year - 1) && posMod(day, 7) == 1 && conjParts >= 16_789)
    {
        day += 1
    }

    let dow = posMod(day, 7)
    if dow == 0 || dow == 3 || dow == 5 {
        day += 1
    }
    return day
}

public func roshHashanahRd(_ year: Int) -> Int {
    hebrewEpochRd + hebrewCalendarElapsedDays(year)
}

public func hebrewYearDays(_ year: Int) -> Int {
    hebrewCalendarElapsedDays(year + 1) - hebrewCalendarElapsedDays(year)
}

public func hebrewMonthDays(year: Int, month: HebrewMonth) -> Int {
    switch month {
    case .nisan, .sivan, .av, .tishrei, .shevat:
        return 30
    case .iyar, .tammuz, .elul, .tevet, .adarII:
        return 29
    case .cheshvan:
        return posMod(hebrewYearDays(year), 10) == 5 ? 30 : 29
    case .kislev:
        return posMod(hebrewYearDays(year), 10) == 3 ? 29 : 30
    case .adar:
        return isHebrewLeapYear(year) ? 30 : 29
    }
}

public func gregorianToRd(_ date: CalendarDate) -> Int {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = TimeZone(secondsFromGMT: 0)!
    let d = gregorian.date(from: DateComponents(year: date.year, month: date.month, day: date.day))!
    return floorDiv(Int(d.timeIntervalSince1970), 86_400) + unixEpochRd
}

/// Return day of week for a Gregorian CalendarDate (0 = Sunday .. 6 = Saturday).
public func dayOfWeek(_ date: CalendarDate) -> Int {
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = TimeZone(secondsFromGMT: 0)!
    let d = gregorian.date(from: DateComponents(year: date.year, month: date.month, day: date.day))!
    // Calendar .weekday is 1 (Sunday) .. 7 (Saturday)
    return gregorian.component(.weekday, from: d) - 1
}

public func hebrewToRd(year: Int, month: HebrewMonth, day: Int) throws -> Int {
    let leap = isHebrewLeapYear(year)
    if month == .adarII && !leap {
        throw ZmanCalculatorError.invalidHebrewDate(year: year, month: month.rawValue, day: day)
    }
    let maxDay = hebrewMonthDays(year: year, month: month)
    guard day >= 1, day <= maxDay else {
        throw ZmanCalculatorError.invalidHebrewDate(year: year, month: month.rawValue, day: day)
    }

    var rd = roshHashanahRd(year)
    let order = leap ? leapMonthOrder : nonLeapMonthOrder
    for m in order {
        if m == month {
            return rd + day - 1
        }
        rd += hebrewMonthDays(year: year, month: m)
    }
    throw ZmanCalculatorError.invalidHebrewDate(year: year, month: month.rawValue, day: day)
}

private func hebrewMonthName(_ month: HebrewMonth, isLeapYear: Bool) -> String {
    switch month {
    case .nisan: return "Nisan"
    case .iyar: return "Iyar"
    case .sivan: return "Sivan"
    case .tammuz: return "Tammuz"
    case .av: return "Av"
    case .elul: return "Elul"
    case .tishrei: return "Tishrei"
    case .cheshvan: return "Cheshvan"
    case .kislev: return "Kislev"
    case .tevet: return "Tevet"
    case .shevat: return "Shevat"
    case .adar: return isLeapYear ? "Adar I" : "Adar"
    case .adarII: return "Adar II"
    }
}

public func gregorianToHebrew(_ date: CalendarDate) -> HebrewDate {
    let rd = gregorianToRd(date)
    var year = floorDiv(rd - hebrewEpochRd, 365) + 1
    while roshHashanahRd(year + 1) <= rd {
        year += 1
    }
    while roshHashanahRd(year) > rd {
        year -= 1
    }

    let leap = isHebrewLeapYear(year)
    let order = leap ? leapMonthOrder : nonLeapMonthOrder
    var remaining = rd - roshHashanahRd(year)

    for month in order {
        let length = hebrewMonthDays(year: year, month: month)
        if remaining < length {
            return HebrewDate(
                year: year,
                month: month,
                day: remaining + 1,
                monthName: hebrewMonthName(month, isLeapYear: leap),
                isLeapYear: leap
            )
        }
        remaining -= length
    }

    preconditionFailure("Unreachable Hebrew date conversion failure")
}
