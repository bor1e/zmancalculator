import Foundation

public func resolveTimeZone(_ timezone: String) throws -> TimeZone {
    guard !timezone.isEmpty, let tz = TimeZone(identifier: timezone) else {
        throw ZmanCalculatorError.invalidTimezone(timezone)
    }
    return tz
}

public func validateCalendarDate(_ date: CalendarDate) throws -> CalendarDate {
    guard (1...12).contains(date.month), (1...31).contains(date.day) else {
        throw ZmanCalculatorError.invalidCalendarDate(year: date.year, month: date.month, day: date.day)
    }
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = TimeZone(secondsFromGMT: 0)!
    guard let probe = gregorian.date(from: DateComponents(year: date.year, month: date.month, day: date.day)) else {
        throw ZmanCalculatorError.invalidCalendarDate(year: date.year, month: date.month, day: date.day)
    }
    let comps = gregorian.dateComponents([.year, .month, .day], from: probe)
    guard comps.year == date.year, comps.month == date.month, comps.day == date.day else {
        throw ZmanCalculatorError.invalidCalendarDate(year: date.year, month: date.month, day: date.day)
    }
    return date
}

public func resolveCalendarDate(_ isoDate: String) throws -> CalendarDate {
    let trimmed = isoDate.trimmingCharacters(in: .whitespacesAndNewlines)
    let parts = trimmed.split(separator: "-", omittingEmptySubsequences: false)
    guard parts.count == 3,
          parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
          let year = Int(parts[0]),
          let month = Int(parts[1]),
          let day = Int(parts[2])
    else {
        throw ZmanCalculatorError.invalidDateString(isoDate)
    }
    return try validateCalendarDate(CalendarDate(year: year, month: month, day: day))
}

public func resolveCalendarDate(_ date: Date, timezone: String) throws -> CalendarDate {
    let tz = try resolveTimeZone(timezone)
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = tz
    let comps = gregorian.dateComponents([.year, .month, .day], from: date)
    return try validateCalendarDate(CalendarDate(year: comps.year!, month: comps.month!, day: comps.day!))
}

private func pad2(_ value: Int) -> String {
    value < 10 ? "0\(value)" : "\(value)"
}

public func formatTime12h(_ date: Date?, timezone: String) -> String {
    guard let date, let tz = TimeZone(identifier: timezone) else {
        return "N/A"
    }
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = tz
    let comps = gregorian.dateComponents([.hour, .minute], from: date)
    let hour24 = comps.hour ?? 0
    let minute = comps.minute ?? 0
    let ampm = hour24 < 12 ? "AM" : "PM"
    let hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12
    return "\(hour12):\(pad2(minute)) \(ampm)"
}

public func formatTime24h(_ date: Date?, timezone: String, includeSeconds: Bool = false) -> String {
    guard let date, let tz = TimeZone(identifier: timezone) else {
        return "N/A"
    }
    var gregorian = Calendar(identifier: .gregorian)
    gregorian.timeZone = tz
    let comps = gregorian.dateComponents([.hour, .minute, .second], from: date)
    let hour = comps.hour ?? 0
    let minute = comps.minute ?? 0
    let second = comps.second ?? 0
    if includeSeconds {
        return "\(pad2(hour)):\(pad2(minute)):\(pad2(second))"
    }
    return "\(pad2(hour)):\(pad2(minute))"
}

public func formatDurationMmSs(_ seconds: Double?) -> String {
    guard let seconds, seconds.isFinite else {
        return "N/A"
    }
    let totalSeconds = Int(floor(seconds + 0.5))
    let minutes = totalSeconds / 60
    let secs = totalSeconds % 60
    return "\(minutes):\(pad2(secs)) min."
}
