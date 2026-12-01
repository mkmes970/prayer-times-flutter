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

  testWidgets('settings open as ordered sections and return to the menu',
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
    final menu = [
      'مواقيت الصلاة حسب المنطقة',
      'اسم المسجد',
      'أذكار الصباح والمساء',
      'السمات',
    ];
    for (final title in menu) {
      expect(find.byKey(ValueKey('settings-menu:$title')), findsOneWidget);
    }
    final list = tester.widget<ListView>(find.byType(ListView).first);
    final children =
        (list.childrenDelegate as SliverChildListDelegate).children;
    expect(
      children
          .take(4)
          .map((child) => (child as ListTile).title as Text)
          .map((text) => text.data),
      menu,
    );

    await tester.tap(find.byKey(ValueKey('settings-menu:${menu[0]}')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('settings-details:${menu[0]}')), findsOneWidget);
    expect(find.text('حفظ المنطقة الحالية'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('settings-menu:${menu[0]}')), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('settings-menu:${menu[2]}')));
    await tester.pumpAndSettle();
    final dailyToggle =
        find.byKey(const ValueKey('daily-adhkar-images-toggle'));
    expect(tester.widget<SwitchListTile>(dailyToggle).value, isFalse);
    await tester.tap(dailyToggle);
    await tester.pumpAndSettle();
    expect(controller.settings.dailyAdhkarImagesEnabled, isTrue);
    expect(repository.data.settings.dailyAdhkarImagesEnabled, isTrue);
    await tester.tap(find.byTooltip('قائمة الإعدادات'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('settings-menu:السمات')));
    await tester.pumpAndSettle();
    expect(find.byType(AppearanceScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('settings-menu:السمات')), findsOneWidget);

    await tester
        .tap(find.byKey(const ValueKey('settings-menu:تنبيه إقامة الصلاة')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('iqama-notice-toggle')), findsOneWidget);
    final noticeToggle = find.byKey(const ValueKey('iqama-notice-toggle'));
    expect(tester.widget<SwitchListTile>(noticeToggle).value, isFalse);
    await tester.tap(noticeToggle);
    await tester.pumpAndSettle();
    expect(controller.settings.iqamaNoticeEnabled, isTrue);
    expect(repository.data.settings.iqamaNoticeEnabled, isTrue);
    await tester.tap(find.byTooltip('قائمة الإعدادات'));
    await tester.pumpAndSettle();

    expect(
      controller.regions.values.map((region) => region.name),
      contains('مواقيت الصلاة لقرية تل الذهب'),
    );
  });
}
