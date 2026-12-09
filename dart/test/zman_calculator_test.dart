import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:zman_calculator/zman_calculator.dart';

ZmanLocation _parseLocation(Map<String, dynamic> json) => ZmanLocation(
      name: json['name'] as String?,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timezone: json['timezone'] as String,
      candleLightingMinutes: json['candleLightingMinutes'] as int?,
    );

ZmanKey _zmanKeyFromName(String name) =>
    ZmanKey.values.firstWhere((k) => k.name == name);

void main() {
  final specFile = File('../spec/test-vectors.json');
  final vectors =
      jsonDecode(specFile.readAsStringSync()) as Map<String, dynamic>;

  group('Shared Spec Vectors (spec/test-vectors.json)', () {
    test('verifies all 9 Chabad.org screenshot vectors', () {
      for (final raw in vectors['chabadScreenshots'] as List<dynamic>) {
        final tc = raw as Map<String, dynamic>;
        final label = tc['label'] as String;
        final loc = _parseLocation(tc['location'] as Map<String, dynamic>);
        final info = getJewishDayInfo(tc['date'] as String, loc);

        final expHeb = tc['expectedHebrewDate'] as Map<String, dynamic>;
        expect(info.hebrewDate.year, expHeb['year'], reason: label);
        expect(info.hebrewDate.month.number, expHeb['month'], reason: label);
        expect(info.hebrewDate.day, expHeb['day'], reason: label);
        expect(info.hebrewDate.monthName, expHeb['monthName'], reason: label);
        expect(
          info.zmanim.alotUsedMidnightFallback,
          tc['expectedAlotFallback'],
          reason: label,
        );

        final shaahSec = info.zmanim.shaahZmanitMs! / 1000.0;
        expect(
          (shaahSec - (tc['expectedShaahSec'] as num)).abs(),
          lessThanOrEqualTo(1.5),
          reason: label,
        );

        final expTimes = tc['expectedTimes'] as Map<String, dynamic>;
        for (final entry in expTimes.entries) {
          final key = _zmanKeyFromName(entry.key);
          final actual = formatTime12h(
            info.zmanim.rounded[key],
            info.zmanim.location.timezone,
          );
          expect(actual, entry.value, reason: '$label.${entry.key}');
        }

        expect(info.chanukahDay, tc['expectedChanukahDay'], reason: label);
        final expLights = tc['expectedChanukahLights'] as int?;
        if (expLights == null) {
          expect(info.chanukahLighting, isNull, reason: label);
        } else {
          expect(info.chanukahLighting?.lights, expLights, reason: label);
          expect(
            info.chanukahLighting?.relation.wireName,
            tc['expectedChanukahRelation'],
            reason: label,
          );
          expect(
            info.chanukahLighting?.formatted12h,
            tc['expectedChanukahTime12h'],
            reason: label,
          );
          expect(
            info.chanukahLighting?.earliestFormatted12h,
            tc['expectedChanukahEarliest12h'],
            reason: label,
          );
        }

        expect(
          info.eveningCandleLighting?.formatted12h,
          tc['expectedCandleLighting12h'],
          reason: label,
        );
      }
    });

    test('verifies all candle lighting vectors', () {
      for (final raw in vectors['candleLightingCases'] as List<dynamic>) {
        final tc = raw as Map<String, dynamic>;
        final label = tc['label'] as String;
        final loc = _parseLocation(tc['location'] as Map<String, dynamic>);
        final overrideMin = tc['overrideMinutes'] as int?;
        final res = calculateCandleLighting(
          tc['date'] as String,
          loc,
          options: overrideMin != null
              ? ZmanimOptions(candleLightingMinutes: overrideMin)
              : null,
        );
        expect(res.offsetMinutes, tc['expectedOffsetMinutes'], reason: label);
        expect(
          res.formatted.candleLighting12h,
          tc['expectedCandleLighting12h'],
          reason: label,
        );
        expect(
          res.formatted.candleLighting24h,
          tc['expectedCandleLighting24h'],
          reason: label,
        );
        expect(res.formatted.shkiah12h, tc['expectedShkiah12h'], reason: label);
        expect(
          res.formatted.shabbatEnds12h,
          tc['expectedShabbatEnds12h'],
          reason: label,
        );
        expect(
          res.formatted.shabbatEnds24h,
          tc['expectedShabbatEnds24h'],
          reason: label,
        );
      }
    });

    test('verifies all Jewish event vectors', () {
      for (final raw in vectors['jewishEventCases'] as List<dynamic>) {
        final tc = raw as Map<String, dynamic>;
        final label = tc['label'] as String;
        final loc = _parseLocation(tc['location'] as Map<String, dynamic>);
        final info = getJewishDayInfo(
          tc['date'] as String,
          loc,
          options: JewishDayOptions(inIsrael: tc['inIsrael'] as bool),
        );
        expect(info.isShabbat, tc['expectedIsShabbat'], reason: label);
        expect(info.yomTov?.id.wireName, tc['expectedYomTovId'], reason: label);
        expect(
          info.eveningCandleLighting?.occasion.wireName,
          tc['expectedEveningOccasion'],
          reason: label,
        );
        expect(
          info.eveningCandleLighting?.timing.wireName,
          tc['expectedEveningTiming'],
          reason: label,
        );
        expect(
          info.eveningCandleLighting?.fromPreExistingFlame,
          tc['expectedFromPreExistingFlame'],
          reason: label,
        );
        expect(
          info.shabbatOrYomTovEnds?.endingName,
          tc['expectedEndsName'],
          reason: label,
        );
        expect(
          info.chanukahLighting?.lights,
          tc['expectedChanukahLights'],
          reason: label,
        );
      }
    });

    test('verifies all fast day vectors', () {
      for (final raw in vectors['fastDayCases'] as List<dynamic>) {
        final tc = raw as Map<String, dynamic>;
        final label = tc['label'] as String;
        final loc = _parseLocation(tc['location'] as Map<String, dynamic>);
        final info = getJewishDayInfo(tc['date'] as String, loc);
        expect(info.fast?.id.wireName, tc['expectedFastId'], reason: label);
        expect(
          info.fast?.isMajorFast,
          tc['expectedIsMajorFast'],
          reason: label,
        );
        expect(
          info.fast?.isPostponedOrAdvanced,
          tc['expectedPostponedOrAdvanced'],
          reason: label,
        );
        expect(
          info.fast?.beginsBasis.wireName,
          tc['expectedBeginsBasis'],
          reason: label,
        );
        expect(
          info.fast?.endsBasis.wireName,
          tc['expectedEndsBasis'],
          reason: label,
        );
        expect(
          info.eveningFastBegins?.id.wireName,
          tc['expectedEveningFastBeginsId'],
          reason: label,
        );
      }
    });

    test('verifies edge cases and half-up rounding parity', () {
      final edge = vectors['edgeCases'] as Map<String, dynamic>;
      for (final raw in edge['dstTransitions'] as List<dynamic>) {
        final dt = raw as Map<String, dynamic>;
        final info = getJewishDayInfo(dt['date'] as String, PresetCities.berlin);
        expect(
          formatTime24h(info.zmanim.rounded.hanetz, 'Europe/Berlin'),
          dt['expectedHanetz24h'],
        );
      }

      for (final raw in edge['utcDateRollovers'] as List<dynamic>) {
        final locMap = raw as Map<String, dynamic>;
        final info = getJewishDayInfo(
          locMap['date'] as String,
          _parseLocation(locMap),
        );
        expect(
          info.zmanim.rounded.shkiah!.millisecondsSinceEpoch,
          greaterThan(info.zmanim.rounded.hanetz!.millisecondsSinceEpoch),
        );
      }

      final polarMap = edge['polarNight'] as Map<String, dynamic>;
      final polar = getJewishDayInfo(
        polarMap['date'] as String,
        _parseLocation(polarMap),
      );
      expect(polar.zmanim.rounded.hanetz, isNull);
      expect(polar.zmanim.rounded.shkiah, isNull);
      expect(
        formatTime12h(polar.zmanim.rounded.hanetz, polarMap['timezone'] as String),
        'N/A',
      );

      final t29 = DateTime.fromMillisecondsSinceEpoch(1796799540000 + 29999, isUtc: true);
      final t30 = DateTime.fromMillisecondsSinceEpoch(1796799540000 + 30000, isUtc: true);
      expect(roundToMinute(t29, RoundingMode.nearest)?.millisecondsSinceEpoch, 1796799540000);
      expect(roundToMinute(t30, RoundingMode.nearest)?.millisecondsSinceEpoch, 1796799600000);
    });
  });
}
