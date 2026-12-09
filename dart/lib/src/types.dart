class CalendarDate {
  final int year;
  final int month;
  final int day;

  const CalendarDate({
    required this.year,
    required this.month,
    required this.day,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CalendarDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

class ZmanLocation {
  final double latitude;
  final double longitude;
  final String timezone;
  final String? name;
  final int? candleLightingMinutes;

  const ZmanLocation({
    required this.latitude,
    required this.longitude,
    required this.timezone,
    this.name,
    this.candleLightingMinutes,
  });
}

class ResolvedLocation {
  final String name;
  final double latitude;
  final double longitude;
  final String timezone;
  final int candleLightingMinutes;

  const ResolvedLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.candleLightingMinutes,
  });
}

enum RoundingMode { floor, ceil, nearest }

class ZmanimOptions {
  final int? candleLightingMinutes;

  const ZmanimOptions({this.candleLightingMinutes});
}

enum ZmanKey {
  alotHashachar,
  misheyakir,
  hanetz,
  sofZmanShema,
  sofZmanTefillah,
  sofZmanBiurChametz,
  chatzotHayom,
  minchahGedolah,
  minchahKetanah,
  plagHaminchah,
  candleLighting,
  shkiah,
  tzeitHakochavim,
  shabbatEnds,
  chatzotHalailah,
}

class ZmanimTimes {
  final DateTime? alotHashachar;
  final DateTime? misheyakir;
  final DateTime? hanetz;
  final DateTime? sofZmanShema;
  final DateTime? sofZmanTefillah;
  final DateTime? sofZmanBiurChametz;
  final DateTime? chatzotHayom;
  final DateTime? minchahGedolah;
  final DateTime? minchahKetanah;
  final DateTime? plagHaminchah;
  final DateTime? candleLighting;
  final DateTime? shkiah;
  final DateTime? tzeitHakochavim;
  final DateTime? shabbatEnds;
  final DateTime? chatzotHalailah;

  const ZmanimTimes({
    required this.alotHashachar,
    required this.misheyakir,
    required this.hanetz,
    required this.sofZmanShema,
    required this.sofZmanTefillah,
    required this.sofZmanBiurChametz,
    required this.chatzotHayom,
    required this.minchahGedolah,
    required this.minchahKetanah,
    required this.plagHaminchah,
    required this.candleLighting,
    required this.shkiah,
    required this.tzeitHakochavim,
    required this.shabbatEnds,
    required this.chatzotHalailah,
  });

  DateTime? operator [](ZmanKey key) => switch (key) {
        ZmanKey.alotHashachar => alotHashachar,
        ZmanKey.misheyakir => misheyakir,
        ZmanKey.hanetz => hanetz,
        ZmanKey.sofZmanShema => sofZmanShema,
        ZmanKey.sofZmanTefillah => sofZmanTefillah,
        ZmanKey.sofZmanBiurChametz => sofZmanBiurChametz,
        ZmanKey.chatzotHayom => chatzotHayom,
        ZmanKey.minchahGedolah => minchahGedolah,
        ZmanKey.minchahKetanah => minchahKetanah,
        ZmanKey.plagHaminchah => plagHaminchah,
        ZmanKey.candleLighting => candleLighting,
        ZmanKey.shkiah => shkiah,
        ZmanKey.tzeitHakochavim => tzeitHakochavim,
        ZmanKey.shabbatEnds => shabbatEnds,
        ZmanKey.chatzotHalailah => chatzotHalailah,
      };
}

class ZmanimExactTimes {
  final DateTime? alotHashachar;
  final DateTime? misheyakir;
  final DateTime? hanetz;
  final DateTime? hanetzAmiti;
  final DateTime? sofZmanShema;
  final DateTime? sofZmanTefillah;
  final DateTime? sofZmanBiurChametz;
  final DateTime? chatzotHayom;
  final DateTime? minchahGedolah;
  final DateTime? minchahKetanah;
  final DateTime? plagHaminchah;
  final DateTime? candleLighting;
  final DateTime? shkiah;
  final DateTime? shkiahAmitis;
  final DateTime? tzeitHakochavim;
  final DateTime? shabbatEnds;
  final DateTime? chatzotHalailah;

  const ZmanimExactTimes({
    required this.alotHashachar,
    required this.misheyakir,
    required this.hanetz,
    required this.hanetzAmiti,
    required this.sofZmanShema,
    required this.sofZmanTefillah,
    required this.sofZmanBiurChametz,
    required this.chatzotHayom,
    required this.minchahGedolah,
    required this.minchahKetanah,
    required this.plagHaminchah,
    required this.candleLighting,
    required this.shkiah,
    required this.shkiahAmitis,
    required this.tzeitHakochavim,
    required this.shabbatEnds,
    required this.chatzotHalailah,
  });
}

class ZmanimResult {
  final CalendarDate date;
  final ResolvedLocation location;
  final ZmanimExactTimes exact;
  final ZmanimTimes rounded;
  final int? shaahZmanitMs;
  final bool alotUsedMidnightFallback;

  const ZmanimResult({
    required this.date,
    required this.location,
    required this.exact,
    required this.rounded,
    required this.shaahZmanitMs,
    required this.alotUsedMidnightFallback,
  });
}

class CandleLightingFormatted {
  final String candleLighting12h;
  final String candleLighting24h;
  final String shkiah12h;
  final String shkiah24h;
  final String shabbatEnds12h;
  final String shabbatEnds24h;

  const CandleLightingFormatted({
    required this.candleLighting12h,
    required this.candleLighting24h,
    required this.shkiah12h,
    required this.shkiah24h,
    required this.shabbatEnds12h,
    required this.shabbatEnds24h,
  });
}

class CandleLightingResult {
  final CalendarDate date;
  final ResolvedLocation location;
  final int offsetMinutes;
  final DateTime? candleLighting;
  final DateTime? candleLightingExact;
  final DateTime? shkiah;
  final DateTime? shkiahExact;
  final DateTime? shabbatEnds;
  final DateTime? shabbatEndsExact;
  final DateTime? plagHaminchah;
  final CandleLightingFormatted formatted;

  const CandleLightingResult({
    required this.date,
    required this.location,
    required this.offsetMinutes,
    required this.candleLighting,
    required this.candleLightingExact,
    required this.shkiah,
    required this.shkiahExact,
    required this.shabbatEnds,
    required this.shabbatEndsExact,
    required this.plagHaminchah,
    required this.formatted,
  });
}

/// Biblical Hebrew month numbering (1 = Nisan .. 7 = Tishrei .. 12 = Adar / Adar I, 13 = Adar II).
enum HebrewMonth {
  nisan(1),
  iyar(2),
  sivan(3),
  tammuz(4),
  av(5),
  elul(6),
  tishrei(7),
  cheshvan(8),
  kislev(9),
  tevet(10),
  shevat(11),
  adar(12),
  adarII(13);

  final int number;
  const HebrewMonth(this.number);
}

class HebrewDate {
  final int year;
  final HebrewMonth month;
  final int day;
  final String monthName;
  final bool isLeapYear;

  const HebrewDate({
    required this.year,
    required this.month,
    required this.day,
    required this.monthName,
    required this.isLeapYear,
  });
}

enum HolidayId {
  roshHashanah1('rosh_hashanah_1'),
  roshHashanah2('rosh_hashanah_2'),
  yomKippur('yom_kippur'),
  sukkot1('sukkot_1'),
  sukkot2('sukkot_2'),
  sheminiAtzeret('shemini_atzeret'),
  simchatTorah('simchat_torah'),
  pesach1('pesach_1'),
  pesach2('pesach_2'),
  pesach7('pesach_7'),
  pesach8('pesach_8'),
  shavuot1('shavuot_1'),
  shavuot2('shavuot_2');

  final String wireName;
  const HolidayId(this.wireName);
}

class YomTovInfo {
  final HolidayId id;
  final String name;

  const YomTovInfo({required this.id, required this.name});
}

enum FastId {
  tzomGedaliah('tzom_gedaliah'),
  yomKippur('yom_kippur'),
  asarahBtevet('asarah_btevet'),
  taanitEsther('taanit_esther'),
  shivahAsarBtammuz('shivah_asar_btammuz'),
  tishaBav('tisha_bav');

  final String wireName;
  const FastId(this.wireName);
}

class JewishDayOptions {
  final bool inIsrael;
  final int? candleLightingMinutes;

  const JewishDayOptions({
    this.inIsrael = false,
    this.candleLightingMinutes,
  });
}

enum CandleLightingOccasion {
  shabbat('shabbat'),
  yomTov('yom_tov'),
  shabbatYomTov('shabbat_yom_tov'),
  yomKippur('yom_kippur');

  final String wireName;
  const CandleLightingOccasion(this.wireName);
}

enum CandleLightingTiming {
  beforeShkiah('beforeShkiah'),
  afterNightfall('afterNightfall');

  final String wireName;
  const CandleLightingTiming(this.wireName);
}

enum LightingRelation {
  at('at'),
  after('after'),
  before('before');

  final String wireName;
  const LightingRelation(this.wireName);
}

class EveningCandleLighting {
  final CandleLightingOccasion occasion;
  final String occasionName;
  final CandleLightingTiming timing;
  final LightingRelation relation;
  final bool fromPreExistingFlame;
  final int? offsetMinutes;
  final DateTime? time;
  final DateTime? exact;
  final String formatted12h;
  final String formatted24h;

  const EveningCandleLighting({
    required this.occasion,
    required this.occasionName,
    required this.timing,
    required this.relation,
    required this.fromPreExistingFlame,
    required this.offsetMinutes,
    required this.time,
    required this.exact,
    required this.formatted12h,
    required this.formatted24h,
  });
}

class ShabbatOrYomTovEnds {
  final String endingName;
  final DateTime? time;
  final DateTime? exact;
  final String formatted12h;
  final String formatted24h;

  const ShabbatOrYomTovEnds({
    required this.endingName,
    required this.time,
    required this.exact,
    required this.formatted12h,
    required this.formatted24h,
  });
}

enum ChanukahBasis {
  shkiah('shkiah'),
  candleLighting('candleLighting'),
  shabbatEnds('shabbatEnds');

  final String wireName;
  const ChanukahBasis(this.wireName);
}

class ChanukahLighting {
  final int lights;
  final ChanukahBasis basis;
  final LightingRelation relation;
  final DateTime? time;
  final DateTime? exact;
  final String formatted12h;
  final String formatted24h;
  final DateTime? earliestTime;
  final String? earliestFormatted12h;
  final String? earliestFormatted24h;

  const ChanukahLighting({
    required this.lights,
    required this.basis,
    required this.relation,
    required this.time,
    required this.exact,
    required this.formatted12h,
    required this.formatted24h,
    required this.earliestTime,
    required this.earliestFormatted12h,
    required this.earliestFormatted24h,
  });
}

enum FastBeginsBasis {
  alotHashachar('alotHashachar'),
  shkiah('shkiah'),
  candleLighting('candleLighting');

  final String wireName;
  const FastBeginsBasis(this.wireName);
}

enum FastEndsBasis {
  tzeitHakochavim('tzeitHakochavim'),
  shabbatEnds('shabbatEnds');

  final String wireName;
  const FastEndsBasis(this.wireName);
}

class FastDayInfo {
  final FastId id;
  final String name;
  final bool isMajorFast;
  final bool isPostponedOrAdvanced;
  final bool beginsOnPreviousEvening;
  final CalendarDate beginsDate;
  final FastBeginsBasis beginsBasis;
  final DateTime? begins;
  final DateTime? beginsExact;
  final String beginsFormatted12h;
  final String beginsFormatted24h;
  final CalendarDate endsDate;
  final FastEndsBasis endsBasis;
  final DateTime? ends;
  final DateTime? endsExact;
  final String endsFormatted12h;
  final String endsFormatted24h;

  const FastDayInfo({
    required this.id,
    required this.name,
    required this.isMajorFast,
    required this.isPostponedOrAdvanced,
    required this.beginsOnPreviousEvening,
    required this.beginsDate,
    required this.beginsBasis,
    required this.begins,
    required this.beginsExact,
    required this.beginsFormatted12h,
    required this.beginsFormatted24h,
    required this.endsDate,
    required this.endsBasis,
    required this.ends,
    required this.endsExact,
    required this.endsFormatted12h,
    required this.endsFormatted24h,
  });
}

class DaySummaryResult {
  final CalendarDate date;
  final int dayOfWeek;
  final HebrewDate hebrewDate;
  final bool inIsrael;
  final ZmanimResult zmanim;
  final bool isShabbat;
  final YomTovInfo? yomTov;
  final int? chanukahDay;
  final EveningCandleLighting? eveningCandleLighting;
  final ShabbatOrYomTovEnds? shabbatOrYomTovEnds;
  final ChanukahLighting? chanukahLighting;
  final FastDayInfo? fast;
  final FastDayInfo? eveningFastBegins;

  const DaySummaryResult({
    required this.date,
    required this.dayOfWeek,
    required this.hebrewDate,
    required this.inIsrael,
    required this.zmanim,
    required this.isShabbat,
    required this.yomTov,
    required this.chanukahDay,
    required this.eveningCandleLighting,
    required this.shabbatOrYomTovEnds,
    required this.chanukahLighting,
    required this.fast,
    required this.eveningFastBegins,
  });
}
