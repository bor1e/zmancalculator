import 'astronomy.dart';
import 'format.dart';
import 'hebrew_calendar.dart';
import 'rounding.dart';
import 'types.dart';
import 'zmanim.dart';

class _FastClassification {
  final FastId id;
  final String name;
  final bool isMajorFast;
  final bool isPostponedOrAdvanced;

  const _FastClassification({
    required this.id,
    required this.name,
    required this.isMajorFast,
    required this.isPostponedOrAdvanced,
  });
}

YomTovInfo? _getYomTovForHebrewDate(HebrewDate hebrewDate, bool inIsrael) {
  final month = hebrewDate.month;
  final day = hebrewDate.day;

  if (month == HebrewMonth.tishrei) {
    if (day == 1) return const YomTovInfo(id: HolidayId.roshHashanah1, name: 'Rosh Hashanah I');
    if (day == 2) return const YomTovInfo(id: HolidayId.roshHashanah2, name: 'Rosh Hashanah II');
    if (day == 10) return const YomTovInfo(id: HolidayId.yomKippur, name: 'Yom Kippur');
    if (day == 15) return const YomTovInfo(id: HolidayId.sukkot1, name: 'Sukkot I');
    if (day == 16 && !inIsrael) {
      return const YomTovInfo(id: HolidayId.sukkot2, name: 'Sukkot II');
    }
    if (day == 22) {
      return YomTovInfo(
        id: HolidayId.sheminiAtzeret,
        name: inIsrael ? 'Shemini Atzeret / Simchat Torah' : 'Shemini Atzeret',
      );
    }
    if (day == 23 && !inIsrael) {
      return const YomTovInfo(id: HolidayId.simchatTorah, name: 'Simchat Torah');
    }
  }

  if (month == HebrewMonth.nisan) {
    if (day == 15) return const YomTovInfo(id: HolidayId.pesach1, name: 'Pesach I');
    if (day == 16 && !inIsrael) {
      return const YomTovInfo(id: HolidayId.pesach2, name: 'Pesach II');
    }
    if (day == 21) return const YomTovInfo(id: HolidayId.pesach7, name: 'Pesach VII');
    if (day == 22 && !inIsrael) {
      return const YomTovInfo(id: HolidayId.pesach8, name: 'Pesach VIII');
    }
  }

  if (month == HebrewMonth.sivan) {
    if (day == 6) return const YomTovInfo(id: HolidayId.shavuot1, name: 'Shavuot I');
    if (day == 7 && !inIsrael) {
      return const YomTovInfo(id: HolidayId.shavuot2, name: 'Shavuot II');
    }
  }

  return null;
}

_FastClassification? _identifyFastForDate(CalendarDate date, HebrewDate hebrewDate) {
  final dow = dayOfWeek(date);
  final month = hebrewDate.month;
  final day = hebrewDate.day;

  if (month == HebrewMonth.tishrei && day == 3 && dow != 6) {
    return const _FastClassification(
      id: FastId.tzomGedaliah,
      name: 'Tzom Gedaliah',
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    );
  }
  if (month == HebrewMonth.tishrei && day == 4 && dow == 0) {
    return const _FastClassification(
      id: FastId.tzomGedaliah,
      name: 'Tzom Gedaliah',
      isMajorFast: false,
      isPostponedOrAdvanced: true,
    );
  }
  if (month == HebrewMonth.tishrei && day == 10) {
    return const _FastClassification(
      id: FastId.yomKippur,
      name: 'Yom Kippur',
      isMajorFast: true,
      isPostponedOrAdvanced: false,
    );
  }
  if (month == HebrewMonth.tevet && day == 10) {
    return const _FastClassification(
      id: FastId.asarahBtevet,
      name: "Asarah B'Tevet",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    );
  }

  final purimAdar = hebrewDate.isLeapYear ? HebrewMonth.adarII : HebrewMonth.adar;
  if (month == purimAdar && day == 13 && dow != 6) {
    return const _FastClassification(
      id: FastId.taanitEsther,
      name: "Ta'anit Esther",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    );
  }
  if (month == purimAdar && day == 11 && dow == 4) {
    return const _FastClassification(
      id: FastId.taanitEsther,
      name: "Ta'anit Esther",
      isMajorFast: false,
      isPostponedOrAdvanced: true,
    );
  }

  if (month == HebrewMonth.tammuz && day == 17 && dow != 6) {
    return const _FastClassification(
      id: FastId.shivahAsarBtammuz,
      name: "Shivah Asar B'Tammuz",
      isMajorFast: false,
      isPostponedOrAdvanced: false,
    );
  }
  if (month == HebrewMonth.tammuz && day == 18 && dow == 0) {
    return const _FastClassification(
      id: FastId.shivahAsarBtammuz,
      name: "Shivah Asar B'Tammuz",
      isMajorFast: false,
      isPostponedOrAdvanced: true,
    );
  }

  if (month == HebrewMonth.av && day == 9 && dow != 6) {
    return const _FastClassification(
      id: FastId.tishaBav,
      name: "Tisha B'Av",
      isMajorFast: true,
      isPostponedOrAdvanced: false,
    );
  }
  if (month == HebrewMonth.av && day == 10 && dow == 0) {
    return const _FastClassification(
      id: FastId.tishaBav,
      name: "Tisha B'Av",
      isMajorFast: true,
      isPostponedOrAdvanced: true,
    );
  }

  return null;
}

FastDayInfo _buildFastDayInfo(
  _FastClassification classification,
  CalendarDate fastDate,
  ZmanimResult fastZmanim,
  ZmanimResult? erevZmanim,
) {
  final tz = fastZmanim.location.timezone;

  if (!classification.isMajorFast) {
    final beginsExact = fastZmanim.exact.alotHashachar;
    final begins = fastZmanim.rounded.alotHashachar;
    final endsExact = fastZmanim.exact.tzeitHakochavim;
    final ends = fastZmanim.rounded.tzeitHakochavim;

    return FastDayInfo(
      id: classification.id,
      name: classification.name,
      isMajorFast: false,
      isPostponedOrAdvanced: classification.isPostponedOrAdvanced,
      beginsOnPreviousEvening: false,
      beginsDate: fastDate,
      beginsBasis: FastBeginsBasis.alotHashachar,
      begins: begins,
      beginsExact: beginsExact,
      beginsFormatted12h: formatTime12h(begins, tz),
      beginsFormatted24h: formatTime24h(begins, tz),
      endsDate: fastDate,
      endsBasis: FastEndsBasis.tzeitHakochavim,
      ends: ends,
      endsExact: endsExact,
      endsFormatted12h: formatTime12h(ends, tz),
      endsFormatted24h: formatTime24h(ends, tz),
    );
  }

  final erev = erevZmanim!;
  final isYomKippur = classification.id == FastId.yomKippur;
  final beginsBasis = isYomKippur ? FastBeginsBasis.candleLighting : FastBeginsBasis.shkiah;
  final beginsExact = isYomKippur ? erev.exact.candleLighting : erev.exact.shkiah;
  final begins = isYomKippur
      ? erev.rounded.candleLighting
      : roundToMinute(erev.exact.shkiah, RoundingMode.floor);

  final endsBasis = isYomKippur ? FastEndsBasis.shabbatEnds : FastEndsBasis.tzeitHakochavim;
  final endsExact = isYomKippur ? fastZmanim.exact.shabbatEnds : fastZmanim.exact.tzeitHakochavim;
  final ends = isYomKippur ? fastZmanim.rounded.shabbatEnds : fastZmanim.rounded.tzeitHakochavim;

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
    beginsFormatted12h: formatTime12h(begins, tz),
    beginsFormatted24h: formatTime24h(begins, tz),
    endsDate: fastDate,
    endsBasis: endsBasis,
    ends: ends,
    endsExact: endsExact,
    endsFormatted12h: formatTime12h(ends, tz),
    endsFormatted24h: formatTime24h(ends, tz),
  );
}

EveningCandleLighting? _resolveEveningCandleLighting(
  int dow,
  YomTovInfo? todayYomTov,
  YomTovInfo? tomorrowYomTov,
  ZmanimResult zmanim,
) {
  final todayIsRest = dow == 6 || todayYomTov != null;
  final tomorrowIsRest = dow == 5 || tomorrowYomTov != null;
  if (!tomorrowIsRest) return null;

  final tz = zmanim.location.timezone;
  final CandleLightingOccasion occasion;
  final String occasionName;

  if (tomorrowYomTov?.id == HolidayId.yomKippur) {
    occasion = CandleLightingOccasion.yomKippur;
    occasionName = 'Yom Kippur';
  } else if (dow == 5 && tomorrowYomTov != null) {
    occasion = CandleLightingOccasion.shabbatYomTov;
    occasionName = 'Shabbat & ${tomorrowYomTov.name}';
  } else if (dow == 5) {
    occasion = CandleLightingOccasion.shabbat;
    occasionName = 'Shabbat';
  } else {
    occasion = CandleLightingOccasion.yomTov;
    occasionName = tomorrowYomTov!.name;
  }

  final useBeforeShkiah = !todayIsRest || dow == 5;
  final timing = useBeforeShkiah
      ? CandleLightingTiming.beforeShkiah
      : CandleLightingTiming.afterNightfall;
  final relation = useBeforeShkiah ? LightingRelation.at : LightingRelation.after;
  final time = useBeforeShkiah ? zmanim.rounded.candleLighting : zmanim.rounded.shabbatEnds;
  final exact = useBeforeShkiah ? zmanim.exact.candleLighting : zmanim.exact.shabbatEnds;

  return EveningCandleLighting(
    occasion: occasion,
    occasionName: occasionName,
    timing: timing,
    relation: relation,
    fromPreExistingFlame: todayIsRest,
    offsetMinutes: useBeforeShkiah ? zmanim.location.candleLightingMinutes : null,
    time: time,
    exact: exact,
    formatted12h: formatTime12h(time, tz),
    formatted24h: formatTime24h(time, tz),
  );
}

ShabbatOrYomTovEnds? _resolveShabbatOrYomTovEnds(
  int dow,
  YomTovInfo? todayYomTov,
  YomTovInfo? tomorrowYomTov,
  ZmanimResult zmanim,
) {
  final todayIsRest = dow == 6 || todayYomTov != null;
  final tomorrowIsRest = dow == 5 || tomorrowYomTov != null;
  if (!todayIsRest || tomorrowIsRest) return null;

  final tz = zmanim.location.timezone;
  final endingName = (dow == 6 && todayYomTov != null)
      ? 'Shabbat & ${todayYomTov.name}'
      : dow == 6
          ? 'Shabbat'
          : todayYomTov!.name;
  final time = zmanim.rounded.shabbatEnds;

  return ShabbatOrYomTovEnds(
    endingName: endingName,
    time: time,
    exact: zmanim.exact.shabbatEnds,
    formatted12h: formatTime12h(time, tz),
    formatted24h: formatTime24h(time, tz),
  );
}

({int? chanukahDay, ChanukahLighting? chanukahLighting}) _computeChanukahForDate(
  CalendarDate calendarDate,
  HebrewDate hebrewDate,
  int dow,
  ZmanimResult zmanim,
) {
  final rd = gregorianToRd(calendarDate);
  final firstEveningRd = hebrewToRd(hebrewDate.year, HebrewMonth.kislev, 24);
  final offset = rd - firstEveningRd;
  final chanukahDay = (offset >= 1 && offset <= 8) ? offset : null;

  final lights = offset + 1;
  if (lights < 1 || lights > 8) {
    return (chanukahDay: chanukahDay, chanukahLighting: null);
  }

  final tz = zmanim.location.timezone;
  final ChanukahBasis basis;
  final LightingRelation relation;
  final DateTime? time;
  final DateTime? exact;
  DateTime? earliestTime;

  if (dow == 5) {
    basis = ChanukahBasis.candleLighting;
    relation = LightingRelation.before;
    time = zmanim.rounded.candleLighting;
    exact = zmanim.exact.candleLighting;
    earliestTime = zmanim.rounded.plagHaminchah;
  } else if (dow == 6) {
    basis = ChanukahBasis.shabbatEnds;
    relation = LightingRelation.after;
    time = zmanim.rounded.shabbatEnds;
    exact = zmanim.exact.shabbatEnds;
  } else {
    basis = ChanukahBasis.shkiah;
    relation = LightingRelation.after;
    time = zmanim.rounded.shkiah;
    exact = zmanim.exact.shkiah;
  }

  return (
    chanukahDay: chanukahDay,
    chanukahLighting: ChanukahLighting(
      lights: lights,
      basis: basis,
      relation: relation,
      time: time,
      exact: exact,
      formatted12h: formatTime12h(time, tz),
      formatted24h: formatTime24h(time, tz),
      earliestTime: earliestTime,
      earliestFormatted12h: earliestTime != null ? formatTime12h(earliestTime, tz) : null,
      earliestFormatted24h: earliestTime != null ? formatTime24h(earliestTime, tz) : null,
    ),
  );
}

ChanukahLighting? getChanukahLighting(
  Object dateInput,
  ZmanLocation location, {
  JewishDayOptions? options,
}) {
  final zOpts = ZmanimOptions(candleLightingMinutes: options?.candleLightingMinutes);
  final zmanim = calculateZmanim(dateInput, location, options: zOpts);
  final hebrewDate = gregorianToHebrew(zmanim.date);
  final dow = dayOfWeek(zmanim.date);
  return _computeChanukahForDate(zmanim.date, hebrewDate, dow, zmanim).chanukahLighting;
}

FastDayInfo? getFastDay(
  Object dateInput,
  ZmanLocation location, {
  JewishDayOptions? options,
}) {
  final zOpts = ZmanimOptions(candleLightingMinutes: options?.candleLightingMinutes);
  final zmanim = calculateZmanim(dateInput, location, options: zOpts);
  final hebrewDate = gregorianToHebrew(zmanim.date);
  final classification = _identifyFastForDate(zmanim.date, hebrewDate);
  if (classification == null) return null;

  final erevZmanim = classification.isMajorFast
      ? calculateZmanim(addDaysToCalendarDate(zmanim.date, -1), location, options: zOpts)
      : null;
  return _buildFastDayInfo(classification, zmanim.date, zmanim, erevZmanim);
}

DaySummaryResult getJewishDayInfo(
  Object dateInput,
  ZmanLocation location, {
  JewishDayOptions? options,
}) {
  final inIsrael = options?.inIsrael ?? false;
  final zOpts = ZmanimOptions(candleLightingMinutes: options?.candleLightingMinutes);
  final zmanim = calculateZmanim(dateInput, location, options: zOpts);
  final calendarDate = zmanim.date;
  final dow = dayOfWeek(calendarDate);
  final hebrewDate = gregorianToHebrew(calendarDate);

  final tomorrowDate = addDaysToCalendarDate(calendarDate, 1);
  final tomorrowHebrew = gregorianToHebrew(tomorrowDate);

  final todayYomTov = _getYomTovForHebrewDate(hebrewDate, inIsrael);
  final tomorrowYomTov = _getYomTovForHebrewDate(tomorrowHebrew, inIsrael);

  final eveningCandleLighting = _resolveEveningCandleLighting(
    dow,
    todayYomTov,
    tomorrowYomTov,
    zmanim,
  );
  final shabbatOrYomTovEnds = _resolveShabbatOrYomTovEnds(
    dow,
    todayYomTov,
    tomorrowYomTov,
    zmanim,
  );
  final chanukah = _computeChanukahForDate(calendarDate, hebrewDate, dow, zmanim);

  final todayFastClass = _identifyFastForDate(calendarDate, hebrewDate);
  final fast = todayFastClass == null
      ? null
      : _buildFastDayInfo(
          todayFastClass,
          calendarDate,
          zmanim,
          todayFastClass.isMajorFast
              ? calculateZmanim(addDaysToCalendarDate(calendarDate, -1), location, options: zOpts)
              : null,
        );

  final tomorrowFastClass = _identifyFastForDate(tomorrowDate, tomorrowHebrew);
  final eveningFastBegins =
      (tomorrowFastClass != null && tomorrowFastClass.isMajorFast)
          ? _buildFastDayInfo(
              tomorrowFastClass,
              tomorrowDate,
              calculateZmanim(tomorrowDate, location, options: zOpts),
              zmanim,
            )
          : null;

  return DaySummaryResult(
    date: calendarDate,
    dayOfWeek: dow,
    hebrewDate: hebrewDate,
    inIsrael: inIsrael,
    zmanim: zmanim,
    isShabbat: dow == 6,
    yomTov: todayYomTov,
    chanukahDay: chanukah.chanukahDay,
    eveningCandleLighting: eveningCandleLighting,
    shabbatOrYomTovEnds: shabbatOrYomTovEnds,
    chanukahLighting: chanukah.chanukahLighting,
    fast: fast,
    eveningFastBegins: eveningFastBegins,
  );
}
