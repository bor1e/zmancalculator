import 'types.dart';

const int _msPerMinute = 60000;

const Map<ZmanKey, RoundingMode> chabadRoundingRules = {
  ZmanKey.alotHashachar: RoundingMode.floor,
  ZmanKey.misheyakir: RoundingMode.ceil,
  ZmanKey.hanetz: RoundingMode.nearest,
  ZmanKey.sofZmanShema: RoundingMode.floor,
  ZmanKey.sofZmanTefillah: RoundingMode.floor,
  ZmanKey.sofZmanBiurChametz: RoundingMode.floor,
  ZmanKey.chatzotHayom: RoundingMode.floor,
  ZmanKey.minchahGedolah: RoundingMode.ceil,
  ZmanKey.minchahKetanah: RoundingMode.ceil,
  ZmanKey.plagHaminchah: RoundingMode.ceil,
  ZmanKey.candleLighting: RoundingMode.floor,
  ZmanKey.shkiah: RoundingMode.nearest,
  ZmanKey.tzeitHakochavim: RoundingMode.ceil,
  ZmanKey.shabbatEnds: RoundingMode.ceil,
  ZmanKey.chatzotHalailah: RoundingMode.floor,
};

/// Round a DateTime to a whole minute in UTC epoch milliseconds so DST transitions
/// never distort wall-clock arithmetic and half-minute boundaries match JS Math.round.
DateTime? roundToMinute(DateTime? date, RoundingMode mode) {
  if (date == null) return null;
  final ms = date.millisecondsSinceEpoch;

  final int roundedMs;
  switch (mode) {
    case RoundingMode.floor:
      roundedMs = (ms / _msPerMinute).floor() * _msPerMinute;
    case RoundingMode.ceil:
      roundedMs = (ms / _msPerMinute).ceil() * _msPerMinute;
    case RoundingMode.nearest:
      roundedMs = ((ms + 30000) / _msPerMinute).floor() * _msPerMinute;
  }

  return DateTime.fromMillisecondsSinceEpoch(roundedMs, isUtc: true);
}
