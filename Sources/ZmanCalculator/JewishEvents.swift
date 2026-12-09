import Foundation

private struct FastClassification {
    let id: FastId
    let name: String
    let isMajorFast: Bool
    let isPostponedOrAdvanced: Bool
}

private func getYomTovForHebrewDate(_ hebrewDate: HebrewDate, inIsrael: Bool) -> YomTovInfo? {
    switch (hebrewDate.month, hebrewDate.day) {
    case (.tishrei, 1):
        return YomTovInfo(id: .roshHashanah1, name: "Rosh Hashanah I")
    case (.tishrei, 2):
        return YomTovInfo(id: .roshHashanah2, name: "Rosh Hashanah II")
    case (.tishrei, 10):
        return YomTovInfo(id: .yomKippur, name: "Yom Kippur")
    case (.tishrei, 15):
        return YomTovInfo(id: .sukkot1, name: "Sukkot I")
    case (.tishrei, 16) where !inIsrael:
        return YomTovInfo(id: .sukkot2, name: "Sukkot II")
    case (.tishrei, 22):
        return YomTovInfo(
            id: .sheminiAtzeret,
            name: inIsrael ? "Shemini Atzeret / Simchat Torah" : "Shemini Atzeret"
        )
    case (.tishrei, 23) where !inIsrael:
        return YomTovInfo(id: .simchatTorah, name: "Simchat Torah")
    case (.nisan, 15):
        return YomTovInfo(id: .pesach1, name: "Pesach I")
    case (.nisan, 16) where !inIsrael:
        return YomTovInfo(id: .pesach2, name: "Pesach II")
    case (.nisan, 21):
        return YomTovInfo(id: .pesach7, name: "Pesach VII")
    case (.nisan, 22) where !inIsrael:
        return YomTovInfo(id: .pesach8, name: "Pesach VIII")
    case (.sivan, 6):
        return YomTovInfo(id: .shavuot1, name: "Shavuot I")
    case (.sivan, 7) where !inIsrael:
        return YomTovInfo(id: .shavuot2, name: "Shavuot II")
    default:
        return nil
    }
}

private func identifyFastForDate(_ date: CalendarDate, hebrewDate: HebrewDate) -> FastClassification? {
    let dow = dayOfWeek(date)
    let purimAdar: HebrewMonth = hebrewDate.isLeapYear ? .adarII : .adar

    switch (hebrewDate.month, hebrewDate.day) {
    case (.tishrei, 3) where dow != 6:
        return FastClassification(id: .tzomGedaliah, name: "Tzom Gedaliah", isMajorFast: false, isPostponedOrAdvanced: false)
    case (.tishrei, 4) where dow == 0:
        return FastClassification(id: .tzomGedaliah, name: "Tzom Gedaliah", isMajorFast: false, isPostponedOrAdvanced: true)
    case (.tishrei, 10):
        return FastClassification(id: .yomKippur, name: "Yom Kippur", isMajorFast: true, isPostponedOrAdvanced: false)
    case (.tevet, 10):
        return FastClassification(id: .asarahBtevet, name: "Asarah B'Tevet", isMajorFast: false, isPostponedOrAdvanced: false)
    case (purimAdar, 13) where dow != 6:
        return FastClassification(id: .taanitEsther, name: "Ta'anit Esther", isMajorFast: false, isPostponedOrAdvanced: false)
    case (purimAdar, 11) where dow == 4:
        return FastClassification(id: .taanitEsther, name: "Ta'anit Esther", isMajorFast: false, isPostponedOrAdvanced: true)
    case (.tammuz, 17) where dow != 6:
        return FastClassification(id: .shivahAsarBtammuz, name: "Shivah Asar B'Tammuz", isMajorFast: false, isPostponedOrAdvanced: false)
    case (.tammuz, 18) where dow == 0:
        return FastClassification(id: .shivahAsarBtammuz, name: "Shivah Asar B'Tammuz", isMajorFast: false, isPostponedOrAdvanced: true)
    case (.av, 9) where dow != 6:
        return FastClassification(id: .tishaBav, name: "Tisha B'Av", isMajorFast: true, isPostponedOrAdvanced: false)
    case (.av, 10) where dow == 0:
        return FastClassification(id: .tishaBav, name: "Tisha B'Av", isMajorFast: true, isPostponedOrAdvanced: true)
    default:
        return nil
    }
}

private func buildFastDayInfo(
    classification: FastClassification,
    fastDate: CalendarDate,
    fastZmanim: ZmanimResult,
    erevZmanim: ZmanimResult?
) -> FastDayInfo {
    let tz = fastZmanim.location.timezone

    if !classification.isMajorFast {
        let beginsExact = fastZmanim.exact.alotHashachar
        let begins = fastZmanim.rounded.alotHashachar
        let endsExact = fastZmanim.exact.tzeitHakochavim
        let ends = fastZmanim.rounded.tzeitHakochavim

        return FastDayInfo(
            id: classification.id,
            name: classification.name,
            isMajorFast: false,
            isPostponedOrAdvanced: classification.isPostponedOrAdvanced,
            beginsOnPreviousEvening: false,
            beginsDate: fastDate,
            beginsBasis: .alotHashachar,
            begins: begins,
            beginsExact: beginsExact,
            beginsFormatted12h: formatTime12h(begins, timezone: tz),
            beginsFormatted24h: formatTime24h(begins, timezone: tz),
            endsDate: fastDate,
            endsBasis: .tzeitHakochavim,
            ends: ends,
            endsExact: endsExact,
            endsFormatted12h: formatTime12h(ends, timezone: tz),
            endsFormatted24h: formatTime24h(ends, timezone: tz)
        )
    }

    let erev = erevZmanim!
    let isYomKippur = classification.id == .yomKippur
    let beginsBasis: FastBeginsBasis = isYomKippur ? .candleLighting : .shkiah
    let beginsExact = isYomKippur ? erev.exact.candleLighting : erev.exact.shkiah
    let begins = isYomKippur ? erev.rounded.candleLighting : roundToMinute(erev.exact.shkiah, mode: .floor)

    let endsBasis: FastEndsBasis = isYomKippur ? .shabbatEnds : .tzeitHakochavim
    let endsExact = isYomKippur ? fastZmanim.exact.shabbatEnds : fastZmanim.exact.tzeitHakochavim
    let ends = isYomKippur ? fastZmanim.rounded.shabbatEnds : fastZmanim.rounded.tzeitHakochavim

    return FastDayInfo(
        id: classification.id,
        name: classification.name,
        isMajorFast: true,
        isPostponedOrAdvanced: classification.isPostponedOrAdvanced,
        beginsOnPreviousEvening: true,
        beginsDate: erev.date,
        beginsBasis: beginsBasis,
        begins: begins,
        beginsExact: beginsExact,
        beginsFormatted12h: formatTime12h(begins, timezone: tz),
        beginsFormatted24h: formatTime24h(begins, timezone: tz),
        endsDate: fastDate,
        endsBasis: endsBasis,
        ends: ends,
        endsExact: endsExact,
        endsFormatted12h: formatTime12h(ends, timezone: tz),
        endsFormatted24h: formatTime24h(ends, timezone: tz)
    )
}

private func resolveEveningCandleLighting(
    dow: Int,
    todayYomTov: YomTovInfo?,
    tomorrowYomTov: YomTovInfo?,
    zmanim: ZmanimResult
) -> EveningCandleLighting? {
    let todayIsRest = dow == 6 || todayYomTov != nil
    let tomorrowIsRest = dow == 5 || tomorrowYomTov != nil
    guard tomorrowIsRest else { return nil }

    let tz = zmanim.location.timezone
    let occasion: CandleLightingOccasion
    let occasionName: String

    if tomorrowYomTov?.id == .yomKippur {
        occasion = .yomKippur
        occasionName = "Yom Kippur"
    } else if dow == 5, let tomorrowYomTov {
        occasion = .shabbatYomTov
        occasionName = "Shabbat & \(tomorrowYomTov.name)"
    } else if dow == 5 {
        occasion = .shabbat
        occasionName = "Shabbat"
    } else {
        occasion = .yomTov
        occasionName = tomorrowYomTov!.name
    }

    let useBeforeShkiah = !todayIsRest || dow == 5
    let timing: CandleLightingTiming = useBeforeShkiah ? .beforeShkiah : .afterNightfall
    let relation: LightingRelation = useBeforeShkiah ? .at : .after
    let time = useBeforeShkiah ? zmanim.rounded.candleLighting : zmanim.rounded.shabbatEnds
    let exact = useBeforeShkiah ? zmanim.exact.candleLighting : zmanim.exact.shabbatEnds

    return EveningCandleLighting(
        occasion: occasion,
        occasionName: occasionName,
        timing: timing,
        relation: relation,
        fromPreExistingFlame: todayIsRest,
        offsetMinutes: useBeforeShkiah ? zmanim.location.candleLightingMinutes : nil,
        time: time,
        exact: exact,
        formatted12h: formatTime12h(time, timezone: tz),
        formatted24h: formatTime24h(time, timezone: tz)
    )
}

private func resolveShabbatOrYomTovEnds(
    dow: Int,
    todayYomTov: YomTovInfo?,
    tomorrowYomTov: YomTovInfo?,
    zmanim: ZmanimResult
) -> ShabbatOrYomTovEnds? {
    let todayIsRest = dow == 6 || todayYomTov != nil
    let tomorrowIsRest = dow == 5 || tomorrowYomTov != nil
    guard todayIsRest && !tomorrowIsRest else { return nil }

    let tz = zmanim.location.timezone
    let endingName: String =
        if dow == 6, let todayYomTov {
            "Shabbat & \(todayYomTov.name)"
        } else if dow == 6 {
            "Shabbat"
        } else {
            todayYomTov!.name
        }
    let time = zmanim.rounded.shabbatEnds

    return ShabbatOrYomTovEnds(
        endingName: endingName,
        time: time,
        exact: zmanim.exact.shabbatEnds,
        formatted12h: formatTime12h(time, timezone: tz),
        formatted24h: formatTime24h(time, timezone: tz)
    )
}

private func computeChanukahForDate(
    calendarDate: CalendarDate,
    hebrewDate: HebrewDate,
    dow: Int,
    zmanim: ZmanimResult
) throws -> (chanukahDay: Int?, chanukahLighting: ChanukahLighting?) {
    let rd = gregorianToRd(calendarDate)
    let firstEveningRd = try hebrewToRd(year: hebrewDate.year, month: .kislev, day: 24)
    let offset = rd - firstEveningRd
    let chanukahDay: Int? = (1...8).contains(offset) ? offset : nil

    let lights = offset + 1
    guard (1...8).contains(lights) else {
        return (chanukahDay, nil)
    }

    let tz = zmanim.location.timezone
    let basis: ChanukahBasis
    let relation: LightingRelation
    let time: Date?
    let exact: Date?
    var earliestTime: Date? = nil

    if dow == 5 {
        basis = .candleLighting
        relation = .before
        time = zmanim.rounded.candleLighting
        exact = zmanim.exact.candleLighting
        earliestTime = zmanim.rounded.plagHaminchah
    } else if dow == 6 {
        basis = .shabbatEnds
        relation = .after
        time = zmanim.rounded.shabbatEnds
        exact = zmanim.exact.shabbatEnds
    } else {
        basis = .shkiah
        relation = .after
        time = zmanim.rounded.shkiah
        exact = zmanim.exact.shkiah
    }

    return (
        chanukahDay,
        ChanukahLighting(
            lights: lights,
            basis: basis,
            relation: relation,
            time: time,
            exact: exact,
            formatted12h: formatTime12h(time, timezone: tz),
            formatted24h: formatTime24h(time, timezone: tz),
            earliestTime: earliestTime,
            earliestFormatted12h: earliestTime.map { formatTime12h($0, timezone: tz) },
            earliestFormatted24h: earliestTime.map { formatTime24h($0, timezone: tz) }
        )
    )
}

public func getChanukahLighting(
    date: CalendarDate,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> ChanukahLighting? {
    let zOpts = options.map { ZmanimOptions(candleLightingMinutes: $0.candleLightingMinutes) }
    let zmanim = try calculateZmanim(date: date, location: location, options: zOpts)
    let hebrewDate = gregorianToHebrew(zmanim.date)
    let dow = dayOfWeek(zmanim.date)
    return try computeChanukahForDate(
        calendarDate: zmanim.date,
        hebrewDate: hebrewDate,
        dow: dow,
        zmanim: zmanim
    ).chanukahLighting
}

public func getChanukahLighting(
    isoDate: String,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> ChanukahLighting? {
    try getChanukahLighting(date: try resolveCalendarDate(isoDate), location: location, options: options)
}

public func getFastDay(
    date: CalendarDate,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> FastDayInfo? {
    let zOpts = options.map { ZmanimOptions(candleLightingMinutes: $0.candleLightingMinutes) }
    let zmanim = try calculateZmanim(date: date, location: location, options: zOpts)
    let hebrewDate = gregorianToHebrew(zmanim.date)
    guard let classification = identifyFastForDate(zmanim.date, hebrewDate: hebrewDate) else {
        return nil
    }
    let erevZmanim = classification.isMajorFast
        ? try calculateZmanim(date: addDaysToCalendarDate(zmanim.date, deltaDays: -1), location: location, options: zOpts)
        : nil
    return buildFastDayInfo(
        classification: classification,
        fastDate: zmanim.date,
        fastZmanim: zmanim,
        erevZmanim: erevZmanim
    )
}

public func getFastDay(
    isoDate: String,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> FastDayInfo? {
    try getFastDay(date: try resolveCalendarDate(isoDate), location: location, options: options)
}

public func getJewishDayInfo(
    date: CalendarDate,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> DaySummaryResult {
    let inIsrael = options?.inIsrael ?? false
    let zOpts = options.map { ZmanimOptions(candleLightingMinutes: $0.candleLightingMinutes) }
    let zmanim = try calculateZmanim(date: date, location: location, options: zOpts)
    let calendarDate = zmanim.date
    let dow = dayOfWeek(calendarDate)
    let hebrewDate = gregorianToHebrew(calendarDate)

    let tomorrowDate = addDaysToCalendarDate(calendarDate, deltaDays: 1)
    let tomorrowHebrew = gregorianToHebrew(tomorrowDate)

    let todayYomTov = getYomTovForHebrewDate(hebrewDate, inIsrael: inIsrael)
    let tomorrowYomTov = getYomTovForHebrewDate(tomorrowHebrew, inIsrael: inIsrael)

    let eveningCandleLighting = resolveEveningCandleLighting(
        dow: dow,
        todayYomTov: todayYomTov,
        tomorrowYomTov: tomorrowYomTov,
        zmanim: zmanim
    )
    let shabbatOrYomTovEnds = resolveShabbatOrYomTovEnds(
        dow: dow,
        todayYomTov: todayYomTov,
        tomorrowYomTov: tomorrowYomTov,
        zmanim: zmanim
    )
    let (chanukahDay, chanukahLighting) = try computeChanukahForDate(
        calendarDate: calendarDate,
        hebrewDate: hebrewDate,
        dow: dow,
        zmanim: zmanim
    )

    let todayFastClass = identifyFastForDate(calendarDate, hebrewDate: hebrewDate)
    let fast: FastDayInfo? =
        if let todayFastClass {
            buildFastDayInfo(
                classification: todayFastClass,
                fastDate: calendarDate,
                fastZmanim: zmanim,
                erevZmanim: todayFastClass.isMajorFast
                    ? try calculateZmanim(date: addDaysToCalendarDate(calendarDate, deltaDays: -1), location: location, options: zOpts)
                    : nil
            )
        } else {
            nil
        }

    let tomorrowFastClass = identifyFastForDate(tomorrowDate, hebrewDate: tomorrowHebrew)
    let eveningFastBegins: FastDayInfo? =
        if let tomorrowFastClass, tomorrowFastClass.isMajorFast {
            buildFastDayInfo(
                classification: tomorrowFastClass,
                fastDate: tomorrowDate,
                fastZmanim: try calculateZmanim(date: tomorrowDate, location: location, options: zOpts),
                erevZmanim: zmanim
            )
        } else {
            nil
        }

    return DaySummaryResult(
        date: calendarDate,
        dayOfWeek: dow,
        hebrewDate: hebrewDate,
        inIsrael: inIsrael,
        zmanim: zmanim,
        isShabbat: dow == 6,
        yomTov: todayYomTov,
        chanukahDay: chanukahDay,
        eveningCandleLighting: eveningCandleLighting,
        shabbatOrYomTovEnds: shabbatOrYomTovEnds,
        chanukahLighting: chanukahLighting,
        fast: fast,
        eveningFastBegins: eveningFastBegins
    )
}

public func getJewishDayInfo(
    isoDate: String,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> DaySummaryResult {
    try getJewishDayInfo(date: try resolveCalendarDate(isoDate), location: location, options: options)
}

public func getJewishDayInfo(
    date: Date,
    location: ZmanLocation,
    options: JewishDayOptions? = nil
) throws -> DaySummaryResult {
    let calDate = try resolveCalendarDate(date, timezone: location.timezone)
    return try getJewishDayInfo(date: calDate, location: location, options: options)
}
