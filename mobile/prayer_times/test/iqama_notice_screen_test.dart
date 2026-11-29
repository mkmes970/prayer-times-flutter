import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/state/prayer_controller.dart';
import 'package:prayer_times/ui/prayer_activity_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime(2026, 11, 29, 13, 15);

  PrayerScreenStatus status(PrayerScreenPhase phase, String label) =>
      PrayerScreenStatus(
        phase: phase,
        label: label,
        prayerId: 'asr',
        startsAt: now,
        endsAt: now.add(const Duration(seconds: 30)),
      );

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('enabled iqama notice shows the approved full-screen message',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 465);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: PrayerActivityScreen(
          status: status(
            PrayerScreenPhase.iqamaCountdown,
            'الوقت المتبقي لإقامة الصلاة',
          ),
          now: now,
          iqamaNoticeEnabled: true,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('رواه البخاري (909)'), findsOneWidget);
    expect(find.text('أيها المصلون الكرام'), findsOneWidget);
    expect(find.text('الإمام هو من يحدد موعد إقامة الصلاة.'), findsOneWidget);
    expect(find.text('لا تقوموا حتى تروا الإمام يتقدم إلى المحراب.'),
        findsOneWidget);
    expect(find.text('العدّاد وُضع لتنظيم الوقت فقط.'), findsOneWidget);
    expect(find.textContaining('أنس بن مالك'), findsNothing);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      Colors.white,
    );
    final salutation = tester.widget<Text>(find.text('أيها المصلون الكرام'));
    expect(salutation.style?.color, const Color(0xFF111111));
    expect(salutation.style?.fontWeight, FontWeight.w700);
    expect(salutation.style?.shadows, isNotEmpty);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('disabled notice preserves the current iqama countdown',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PrayerActivityScreen(
          status: status(
            PrayerScreenPhase.iqamaCountdown,
            'الوقت المتبقي لإقامة الصلاة',
          ),
          now: now,
        ),
      ),
    );

    expect(find.text('الوقت المتبقي لإقامة الصلاة'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('أيها المصلون الكرام'), findsNothing);
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      const Color(0xFFFFF5DF),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('enabled notice fits mosque screen and television sizes',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final size in [
      const Size(800, 360),
      const Size(1920, 1080),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          home: PrayerActivityScreen(
            status: status(
              PrayerScreenPhase.iqamaCountdown,
              'الوقت المتبقي لإقامة الصلاة',
            ),
            now: now,
            iqamaNoticeEnabled: true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('أيها المصلون الكرام'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the new setting does not replace the adhan countdown',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PrayerActivityScreen(
          status: status(
            PrayerScreenPhase.adhanCountdown,
            'الوقت المتبقي لأذان العصر',
          ),
          now: now,
          iqamaNoticeEnabled: true,
        ),
      ),
    );

    expect(find.text('الوقت المتبقي لأذان العصر'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('أيها المصلون الكرام'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
