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

  test('Sharia village contains every annual day and all approved corrections',
      () async {
    final regions = await loadBundledSchedules();
    final region = regions.singleWhere(
      (r) => r.name == 'أوقات الصلاة لقرية شريعة',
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
        // First Fajr is always 15 minutes before second Fajr.
        expect(minutes[1] - minutes[0], 15, reason: '$date fajr gap');
        // Isha is always 75 minutes after Maghrib.
        expect(minutes[6] - minutes[5], 75, reason: '$date isha-maghrib gap');
        date = date.add(const Duration(days: 1));
      }

      // Approved corrections
      expect(region.timesFor(DateTime(year, 1, 12))!['dhuhr'], '12:14');
      expect(region.timesFor(DateTime(year, 2, 27))!['sunrise'], '06:38');
      expect(region.timesFor(DateTime(year, 2, 28))!['sunrise'], '06:37');
      final aug23 = region.timesFor(DateTime(year, 8, 23))!;
      expect(aug23['fajrFirst'], '04:03');
      expect(aug23['fajrSecond'], '04:18');
      expect(region.timesFor(DateTime(year, 8, 31))!['isha'], '19:50');
      expect(region.timesFor(DateTime(year, 9, 13))!['sunrise'], '05:47');
      expect(region.timesFor(DateTime(year, 9, 14))!['sunrise'], '05:47');
      expect(region.timesFor(DateTime(year, 9, 15))!['sunrise'], '05:48');
      expect(region.timesFor(DateTime(year, 11, 1))!['isha'], '18:26');
      expect(region.timesFor(DateTime(year, 11, 2))!['isha'], '18:25');
      expect(region.timesFor(DateTime(year, 11, 3))!['isha'], '18:24');
      expect(region.timesFor(DateTime(year, 11, 12))!['isha'], '18:16');
    }

    // Leap day check
    expect(region.timesFor(DateTime(2028, 2, 29))!['sunrise'], '06:36');
  });

  test('Sharia village becomes available without changing saved selection',
      () async {
    final regions = await loadBundledSchedules();
    final sharia = regions.singleWhere(
      (r) => r.name == 'أوقات الصلاة لقرية شريعة',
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
    await controller.selectRegion(sharia.id);
    repository.data =
        AppData.fromJson(jsonDecode(jsonEncode(repository.data.toJson())));
    final reopened = PrayerController(repository: repository);
    await reopened.initialize();
    addTearDown(reopened.dispose);
    expect(reopened.selectedRegionId, sharia.id);
    expect(reopened.selectedRegion!.name, 'أوقات الصلاة لقرية شريعة');
    expect(
      reopened.selectedRegion!.timesFor(DateTime(2026, 8, 23))!['fajrSecond'],
      '04:18',
    );
    expect(reopened.settings.mosqueName, 'مسجد الاختبار');
    expect(reopened.regions.length, regions.length);
  });
}
