import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/daily_adhkar_programme.dart';
import 'package:prayer_times/models/adhkar_quran.dart';
import 'package:prayer_times/state/prayer_controller.dart';
import 'package:prayer_times/ui/daily_adhkar_screen.dart';
import 'package:prayer_times/ui/prayer_activity_screen.dart';

final _start = DateTime(2026, 6, 10, 5, 28);

PrayerScreenStatus _status(PrayerScreenPhase phase) => PrayerScreenStatus(
      phase: phase,
      label: phase == PrayerScreenPhase.morningAdhkar
          ? 'أذكار الصباح'
          : 'أذكار المساء',
      prayerId: 'fajrSecond',
      startsAt: _start,
      endsAt: _start.add(dailyAdhkarScreenDuration(morningAdhkarProgramme)),
    );

Future<void> _show(WidgetTester tester, Duration elapsed,
    {PrayerScreenPhase phase = PrayerScreenPhase.morningAdhkar}) async {
  await tester.pumpWidget(MaterialApp(
    home:
        PrayerActivityScreen(status: _status(phase), now: _start.add(elapsed)),
  ));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  });
  await tester.pump(const Duration(seconds: 1));
}

String _allText(WidgetTester tester) => [
      for (final widget in tester.widgetList<RichText>(find.byType(RichText)))
        widget.text.toPlainText(),
    ].join('|');

void main() {
  testWidgets('starts with the full title on one line', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _show(tester, const Duration(seconds: 1));
    expect(
        find.byKey(const ValueKey('daily-adhkar-intro-title')), findsOneWidget);
    final title = tester.widget<Text>(
        find.byKey(const ValueKey('daily-adhkar-intro-title')));
    expect(title.style?.fontFamily, 'Amiri');
    expect(find.byKey(const ValueKey('daily-adhkar-counter')), findsNothing);
  });

  testWidgets('reading view shows only the clock as time', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Second repetition of al-Ikhlas.
    await _show(tester, const Duration(seconds: 44));
    expect(
        find.byKey(const ValueKey('daily-adhkar-intro-title')), findsNothing);
    final clock =
        tester.widget<Text>(find.byKey(const ValueKey('daily-adhkar-clock')));
    expect(clock.data, '5:28:44');
    expect(find.text('2'), findsOneWidget);
    final text = _allText(tester);
    expect(text, contains(adhkarQuranPassages[1]));
    expect(find.text(adhkarBasmala), findsOneWidget);
    expect(find.text('3 مرات'), findsOneWidget);
    expect(text, isNot(contains('ثانية')));
    expect(RegExp(r'\d+:\d\d:\d\d').hasMatch(text), isTrue);
    expect(RegExp(r'\d+:\d\d').allMatches(text).length, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('long and short adhkar fit without overflow in portrait',
      (tester) async {
    tester.view.physicalSize = const Size(720, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _show(tester, const Duration(seconds: 20));
    expect(tester.takeException(), isNull);
    await _show(tester, const Duration(seconds: 1374 - 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('closing minute shows all four salawat frames', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _show(tester, const Duration(seconds: 1374 - 30));
    expect(find.byKey(const ValueKey('daily-adhkar-salawat')), findsOneWidget);
    expect(find.byKey(const ValueKey('daily-adhkar-counter')), findsNothing);
    for (final phrase in salawatPhrases) {
      expect(find.text(phrase), findsOneWidget);
    }
  });

  testWidgets('evening uses its own title and list', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _show(tester, const Duration(seconds: 60),
        phase: PrayerScreenPhase.eveningAdhkar);
    expect(find.text('أذكار المساء'), findsOneWidget);
  });

  test('clock uses English twelve-hour digits including seconds', () {
    expect(formatDailyAdhkarClock(DateTime(2026, 1, 1, 0, 5)), '12:05:00');
    expect(formatDailyAdhkarClock(DateTime(2026, 1, 1, 16, 1, 59)), '4:01:59');
  });
}
