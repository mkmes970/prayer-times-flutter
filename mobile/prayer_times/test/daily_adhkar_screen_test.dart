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
    {PrayerScreenPhase phase = PrayerScreenPhase.morningAdhkar,
    Duration pumpDuration = const Duration(seconds: 1)}) async {
  await tester.pumpWidget(MaterialApp(
    home:
        PrayerActivityScreen(status: _status(phase), now: _start.add(elapsed)),
  ));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
  });
  await tester.pump(pumpDuration);
}

String _allText(WidgetTester tester) => [
      for (final widget in tester.widgetList<RichText>(find.byType(RichText)))
        widget.text.toPlainText(),
    ].join('|');

void main() {
  testWidgets('entry and exit alternate physical directions and settle',
      (tester) async {
    tester.view.physicalSize = const Size(1024, 576);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var start = dailyAdhkarIntroDuration;
    Offset offset() {
      final value = tester
          .widget<Transform>(find.byKey(const ValueKey('daily-dhikr-entrance')))
          .transform
          .getTranslation();
      return Offset(value.x, value.y);
    }

    for (var index = 0; index < 4; index++) {
      final entry = morningAdhkarProgramme[index];
      await _show(tester, start + const Duration(milliseconds: 100),
          pumpDuration: Duration.zero);
      final entering = offset();
      expect(index < 2 ? entering.dx : entering.dy,
          index == 0 || index == 2 ? greaterThan(0) : lessThan(0));
      expect(index < 2 ? entering.dy : entering.dx, 0);
      await _show(tester, start + dailyDhikrEntranceDuration,
          pumpDuration: Duration.zero);
      expect(offset(), Offset.zero);
      await _show(
          tester,
          start +
              dailyDhikrEntranceDuration +
              entry.totalDuration +
              const Duration(milliseconds: 200),
          pumpDuration: Duration.zero);
      final exiting = offset();
      final direction = (index + 1) % 4;
      expect(direction < 2 ? exiting.dx : exiting.dy,
          direction == 0 || direction == 2 ? greaterThan(0) : lessThan(0));
      start += entry.screenDuration;
    }
  });

  testWidgets('each new repetition flashes without sliding the text',
      (tester) async {
    tester.view.physicalSize = const Size(1024, 576);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var start = dailyAdhkarIntroDuration;
    for (var index = 0; index < morningAdhkarProgramme.length; index++) {
      final entry = morningAdhkarProgramme[index];
      if (index == 1 || index == 21) {
        for (var repetition = 1;
            repetition <= entry.repetitions;
            repetition++) {
          final time = start +
              dailyDhikrEntranceDuration +
              entry.repetitionDuration * (repetition - 1);
          await _show(tester, time + const Duration(milliseconds: 72),
              pumpDuration: Duration.zero);
          final opacity = tester
              .widget<Opacity>(find.byKey(const ValueKey('daily-dhikr-flash')))
              .opacity;
          expect(opacity, repetition == 1 ? equals(1) : lessThan(.5));
          expect(
              tester
                  .widget<Transform>(
                      find.byKey(const ValueKey('daily-dhikr-entrance')))
                  .transform
                  .getTranslation()
                  .length,
              0);
          await _show(tester, time + dailyDhikrFlashDuration,
              pumpDuration: Duration.zero);
          expect(
              tester
                  .widget<Opacity>(
                      find.byKey(const ValueKey('daily-dhikr-flash')))
                  .opacity,
              1);
        }
      }
      start += entry.screenDuration;
    }
  });

  testWidgets('starts with the full title on one line', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _show(tester, const Duration(seconds: 1));
    expect(
        find.byKey(const ValueKey('daily-adhkar-intro-title')), findsOneWidget);
    final title = tester
        .widget<Text>(find.byKey(const ValueKey('daily-adhkar-intro-title')));
    expect(title.style?.fontFamily, 'Amiri');
    expect(find.byKey(const ValueKey('daily-adhkar-counter')), findsNothing);
  });

  testWidgets('reading view shows only the clock as time', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // One second into al-Ikhlas's second repetition.
    final secondIkhlasRepetition = dailyAdhkarIntroDuration +
        morningAdhkarProgramme[0].screenDuration +
        dailyDhikrEntranceDuration +
        morningAdhkarProgramme[1].repetitionDuration +
        const Duration(seconds: 1);
    await _show(tester, secondIkhlasRepetition);
    expect(
        find.byKey(const ValueKey('daily-adhkar-intro-title')), findsNothing);
    final clock =
        tester.widget<Text>(find.byKey(const ValueKey('daily-adhkar-clock')));
    expect(clock.data, '5:28:39');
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
    await _show(
        tester,
        dailyAdhkarScreenDuration(morningAdhkarProgramme) -
            const Duration(seconds: 400));
    expect(tester.takeException(), isNull);
  });

  testWidgets('closing minute shows all four salawat frames', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _show(
        tester,
        dailyAdhkarScreenDuration(morningAdhkarProgramme) -
            const Duration(seconds: 30));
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
