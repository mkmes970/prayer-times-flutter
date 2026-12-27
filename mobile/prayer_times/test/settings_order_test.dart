import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/app_data.dart';
import 'package:prayer_times/services/bundled_schedules.dart';
import 'package:prayer_times/services/local_repository.dart';
import 'package:prayer_times/state/prayer_controller.dart';
import 'package:prayer_times/ui/appearance_screen.dart';
import 'package:prayer_times/ui/settings_screen.dart';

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

  testWidgets('settings show all sections inline in the requested order',
      (tester) async {
    final regions = (await tester.runAsync(loadBundledSchedules))!;
    final repository = _MemoryRepository(
      AppData.empty().withAvailableRegions(regions),
    );
    final controller = PrayerController(repository: repository);
    await tester.runAsync(controller.initialize);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(home: SettingsScreen(controller: controller)),
    );
    final sectionOrder = [
      'مواقيت الصلاة حسب المنطقة',
      'اسم المسجد',
      'أذكار الصباح والمساء',
      'السمات',
    ];
    final list = tester.widget<ListView>(find.byType(ListView).first);
    final children =
        (list.childrenDelegate as SliverChildListDelegate).children;
    final renderedSections = children
        .map((child) => child.key)
        .whereType<ValueKey<String>>()
        .map((key) => key.value)
        .where((key) => key.startsWith('settings-section:'))
        .map((key) => key.substring('settings-section:'.length))
        .toList();
    expect(renderedSections.take(4), sectionOrder);
    final nameSectionIndex = children.indexWhere(
      (child) => child.key == const ValueKey('settings-section:اسم المسجد'),
    );
    final silentToggleIndex = children.indexWhere(
      (child) => child.key == const ValueKey('silent-mode-toggle'),
    );
    final adhkarSectionIndex = children.indexWhere(
      (child) =>
          child.key == const ValueKey('settings-section:أذكار الصباح والمساء'),
    );
    expect(nameSectionIndex, lessThan(silentToggleIndex));
    expect(silentToggleIndex, lessThan(adhkarSectionIndex));
    expect(
        find.byKey(const ValueKey('settings-menu:اسم المسجد')), findsNothing);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('حفظ المنطقة الحالية'),
      350,
      scrollable: scrollable,
    );
    expect(find.text('حفظ المنطقة الحالية'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('daily-adhkar-toggle')),
      350,
      scrollable: scrollable,
    );
    final dailyToggle = find.byKey(const ValueKey('daily-adhkar-toggle'));
    expect(tester.widget<SwitchListTile>(dailyToggle).value, isTrue);
    await tester.tap(dailyToggle);
    await tester.pumpAndSettle();
    expect(controller.settings.dailyAdhkarEnabled, isFalse);
    expect(repository.data.settings.dailyAdhkarEnabled, isFalse);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('settings-section:السمات')),
      350,
      scrollable: scrollable,
    );
    await tester.tap(find.byKey(const ValueKey('settings-section:السمات')));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
        find.byKey(const ValueKey('settings-section:السمات')), findsOneWidget);

    final noticeToggle = find.byKey(const ValueKey('iqama-notice-toggle'));
    await tester.scrollUntilVisible(
      noticeToggle,
      350,
      scrollable: scrollable,
    );
    expect(noticeToggle, findsOneWidget);
    expect(tester.widget<SwitchListTile>(noticeToggle).value, isFalse);
    await tester.tap(noticeToggle);
    await tester.pumpAndSettle();
    expect(controller.settings.iqamaNoticeEnabled, isTrue);
    expect(repository.data.settings.iqamaNoticeEnabled, isTrue);

    expect(
      controller.regions.values.map((region) => region.name),
      contains('مواقيت الصلاة لقرية تل الذهب'),
    );
  });
}
