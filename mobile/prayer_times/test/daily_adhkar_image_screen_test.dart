import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/state/prayer_controller.dart';
import 'package:prayer_times/ui/prayer_activity_screen.dart';

void main() {
  testWidgets('morning image shows synchronized clock and rounded countdown',
      (tester) async {
    final now = DateTime(2026, 6, 10, 5, 0, 45);
    await tester.pumpWidget(MaterialApp(
      home: PrayerActivityScreen(
        now: now,
        status: PrayerScreenStatus(
          phase: PrayerScreenPhase.morningAdhkarImage,
          label: 'أذكار الصباح',
          prayerId: 'fajrSecond',
          startsAt: DateTime(2026, 6, 10, 5),
          endsAt: DateTime(2026, 6, 10, 5, 30),
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('morning-adhkar-image')), findsOneWidget);
    expect(find.text('05:00:45'), findsOneWidget);
    expect(find.text('00:29:15'), findsOneWidget);
    final clock = tester.widget<Text>(
      find.byKey(const ValueKey('daily-adhkar-clock')),
    );
    expect(clock.style?.color, Colors.red.shade800);
  });

  testWidgets('evening status selects the final evening artwork',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: PrayerActivityScreen(
        now: DateTime(2026, 6, 10, 16),
        status: PrayerScreenStatus(
          phase: PrayerScreenPhase.eveningAdhkarImage,
          label: 'أذكار المساء',
          prayerId: 'asr',
          startsAt: DateTime(2026, 6, 10, 16),
          endsAt: DateTime(2026, 6, 10, 16, 30),
        ),
      ),
    ));

    expect(find.byKey(const ValueKey('evening-adhkar-image')), findsOneWidget);
    expect(find.text('00:30:00'), findsOneWidget);
  });
}
