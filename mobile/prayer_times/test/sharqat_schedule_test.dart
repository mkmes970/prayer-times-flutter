import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/app_data.dart';
import 'package:prayer_times/models/prayer_schedule.dart';
import 'package:prayer_times/services/bundled_schedules.dart';
import 'package:prayer_times/services/local_repository.dart';
import 'package:prayer_times/state/prayer_controller.dart';

class _MemoryRepository extends LocalRepository {
  _MemoryRepository(this.data);
  AppData data;

  @override
  Future<AppData> load() async => data;

  @override
  Future<void> save(AppData value) async => data = value;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Sharqat contains every annual day and all approved corrections',
      () async {
    final regions = await loadBundledSchedules();
    final region = regions.singleWhere(
      (r) => r.name == 'مواقيت الصلاة لقضاء الشرقاط',
    );
    expect(region.annualDays.length, 366);
    expect(region.days, isEmpty);
    for (final year in [2026, 2027, 2028]) {
      var date = DateTime(year);
      while (date.year == year) {
        final times = region.timesFor(date)!;
        final minutes = prayerSlots.map((slot) {
          final parts = times[slot.id]!.split(':').map(int.parse).toList();
          return parts[0] * 60 + parts[1];
        }).toList();
        for (var i = 1; i < minutes.length; i++) {
          expect(minutes[i], greaterThan(minutes[i - 1]),
              reason: '$date: ${prayerSlots[i].id}');
        }
        date = date.add(const Duration(days: 1));
      }
      for (var day = 18; day <= 20; day++) {
        expect(region.timesFor(DateTime(year, 1, day))!['asr'],
            '14:${day + 39}');
      }
      expect(region.timesFor(DateTime(year, 7, 12))!['fajrFirst'], '03:15');
      expect(region.timesFor(DateTime(year, 6, 12))!['isha'], '20:47');
      final october = region.timesFor(DateTime(year, 10, 1))!;
      expect(october['fajrFirst'], '04:29');
      expect(october['fajrSecond'], '04:44');
      // 11 o'clock Dhuhr is before noon, never 23:xx.
      expect(region.timesFor(DateTime(year, 10, 31))!['dhuhr'], '11:56');
      expect(region.timesFor(DateTime(year, 11, 1))!['dhuhr'], '11:57');
      expect(region.timesFor(DateTime(year, 11, 21))!['dhuhr'], '12:00');
      // Preserve both printed Fajr columns independently on other dates.
      final september = region.timesFor(DateTime(year, 9, 10))!;
      expect(september['fajrFirst'], '04:10');
      expect(september['fajrSecond'], '04:26');
      expect(region.timesFor(DateTime(year, 10, 23))!['fajrFirst'], '04:44');
      expect(region.timesFor(DateTime(year, 10, 23))!['asr'], '14:57');
      expect(region.timesFor(DateTime(year, 12, 23))!['fajrFirst'], '05:33');
    }
    expect(region.timesFor(DateTime(2028, 2, 29))!['isha'], '19:23');
  });

  test('Sharqat becomes available without changing saved selection or edits',
      () async {
    final regions = await loadBundledSchedules();
    final sharqat = regions.singleWhere(
      (r) => r.name == 'مواقيت الصلاة لقضاء الشرقاط',
    );
    final existing = regions.first;
    final old = AppData(
      regions: {existing.id: existing},
      selectedRegionId: existing.id,
      settings: AppData.empty().settings.copyWith(mosqueName: 'مسجد الاختبار'),
    );
    final merged = old.withAvailableRegions(regions);
    expect(merged.selectedRegionId, existing.id);
    expect(merged.regions[existing.id]!.toJson(), existing.toJson());
    final repository = _MemoryRepository(merged);
    final controller = PrayerController(repository: repository);
    await controller.initialize();
    addTearDown(controller.dispose);
    await controller.selectRegion(sharqat.id);
    repository.data =
        AppData.fromJson(jsonDecode(jsonEncode(repository.data.toJson())));
    final reopened = PrayerController(repository: repository);
    await reopened.initialize();
    addTearDown(reopened.dispose);
    expect(reopened.selectedRegionId, sharqat.id);
    expect(reopened.selectedRegion!.timesFor(DateTime(2026, 6, 12))!['isha'],
        '20:47');
    expect(reopened.settings.mosqueName, 'مسجد الاختبار');
    expect(reopened.regions.length, regions.length);
  });
}
