import '../models/app_data.dart';
import '../models/prayer_schedule.dart';
import '../models/ramadan_schedule.dart';
import 'adhan_alarm_service.dart';
import 'hijri_date.dart';

class SilentModeSchedule {
  const SilentModeSchedule._();

  static const horizonDays = adhanScheduleHorizonDays;
  static const prayerSilenceMinutes = 10;
  static const fridayDhuhrSilenceMinutes = 30;

  static List<Map<String, Object>> build(
    AppData data, {
    required DateTime now,
    int horizonDays = SilentModeSchedule.horizonDays,
  }) {
    final source = data.selectedRegion;
    if (source == null || horizonDays <= 0) return const [];

    final settings = data.settings;
    final correction = Duration(seconds: settings.clockOffsetSeconds);
    final correctedNow = now.add(correction);
    final region = regionWithRamadan(
      source,
      settings.ramadanPlans[data.selectedRegionId],
      (date) => adjustedHijriDate(
        date,
        manualDay: settings.hijriManualDay,
        manualMonth: settings.hijriManualMonth,
        anchorDate: settings.hijriAnchorDate,
        offsetDays: settings.hijriOffsetDays,
      ),
    );
    final events = <Map<String, Object>>[];

    for (var offset = 0; offset < horizonDays; offset++) {
      final date = DateTime(
        correctedNow.year,
        correctedNow.month,
        correctedNow.day + offset,
      );
      final times = region.timesFor(date);
      if (times == null) continue;

      for (final slot in adhanPrayerSlots) {
        final time = times[slot.id];
        if (time == null) continue;
        final match =
            RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(time.trim());
        if (match == null) continue;
        final prayerMinute =
            int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
        final correctedAdhan = DateTime(
          date.year,
          date.month,
          date.day,
          prayerMinute ~/ 60,
          prayerMinute % 60,
        );
        final fridayDhuhr =
            slot.id == 'dhuhr' && date.weekday == DateTime.friday;
        final waitMinutes = settings.iqamaMinutes[slot.id];
        if (!fridayDhuhr && waitMinutes == null) continue;

        final silenceStart = correctedAdhan
            .add(Duration(minutes: fridayDhuhr ? 0 : waitMinutes!))
            .subtract(correction);
        final silenceEnd = silenceStart.add(Duration(
          minutes:
              fridayDhuhr ? fridayDhuhrSilenceMinutes : prayerSilenceMinutes,
        ));
        if (!silenceEnd.isAfter(now)) continue;

        events.add({
          'prayerId': slot.id,
          'startAt': _dateTime(silenceStart),
          'endAt': _dateTime(silenceEnd),
        });
      }
    }

    events.sort(
        (a, b) => (a['startAt']! as String).compareTo(b['startAt']! as String));
    return List.unmodifiable(events);
  }

  static String _dateTime(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}T'
      '${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}:'
      '${date.second.toString().padLeft(2, '0')}';
}
