import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/app_data.dart';
import 'package:prayer_times/models/app_settings.dart';
import 'package:prayer_times/models/prayer_schedule.dart';
import 'package:prayer_times/services/silent_mode_schedule.dart';

void main() {
  final region = PrayerRegion(
    id: 'test-region',
    name: 'منطقة الاختبار',
    days: {
      '2026-10-30': PrayerTimes({
        'fajrFirst': '04:10',
        'fajrSecond': '05:50',
        'sunrise': '06:30',
        'dhuhr': '12:10',
        'asr': '15:00',
        'maghrib': '18:00',
        'isha': '19:30',
      }),
      '2026-10-31': PrayerTimes({
        'fajrFirst': '04:10',
        'fajrSecond': '05:50',
        'sunrise': '06:30',
        'dhuhr': '12:10',
        'asr': '15:00',
        'maghrib': '18:00',
        'isha': '19:30',
      }),
    },
  );

  test('starts after each iqama wait and makes Friday Dhuhr 30 minutes', () {
    final data = AppData(
      regions: {region.id: region},
      selectedRegionId: region.id,
      settings: const AppSettings(
        iqamaMinutes: {
          'fajrSecond': 20,
          'dhuhr': 15,
          'asr': 15,
          'maghrib': 8,
          'isha': 15,
        },
      ),
    );

    final events = SilentModeSchedule.build(
      data,
      now: DateTime(2026, 10, 30, 4),
      horizonDays: 2,
    );
    final fridayFajr =
        events.firstWhere((event) => event['prayerId'] == 'fajrSecond');
    final fridayDhuhr =
        events.firstWhere((event) => event['prayerId'] == 'dhuhr');
    final saturdayDhuhr = events.lastWhere(
      (event) => event['prayerId'] == 'dhuhr',
    );

    expect(fridayFajr['startAt'], '2026-10-30T06:10:00');
    expect(fridayFajr['endAt'], '2026-10-30T06:20:00');
    expect(fridayDhuhr['startAt'], '2026-10-30T12:10:00');
    expect(fridayDhuhr['endAt'], '2026-10-30T12:40:00');
    expect(saturdayDhuhr['startAt'], '2026-10-31T12:25:00');
    expect(saturdayDhuhr['endAt'], '2026-10-31T12:35:00');
    expect(events.every((event) => event['prayerId'] != 'fajrFirst'), isTrue);
  });

  test('applies the saved clock correction to scheduled mode changes', () {
    final data = AppData(
      regions: {region.id: region},
      selectedRegionId: region.id,
      settings: const AppSettings(
        clockOffsetSeconds: 30,
        iqamaMinutes: {'fajrSecond': 20},
      ),
    );
    final events = SilentModeSchedule.build(
      data,
      now: DateTime(2026, 10, 30, 4),
      horizonDays: 1,
    );
    final fajr =
        events.firstWhere((event) => event['prayerId'] == 'fajrSecond');
    expect(fajr['startAt'], '2026-10-30T06:09:30');
    expect(fajr['endAt'], '2026-10-30T06:19:30');
  });
}
