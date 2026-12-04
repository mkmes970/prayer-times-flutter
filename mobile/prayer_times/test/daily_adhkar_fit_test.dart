import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/adhkar_quran.dart';
import 'package:prayer_times/models/daily_adhkar_programme.dart';
import 'package:prayer_times/state/prayer_controller.dart';
import 'package:prayer_times/ui/daily_adhkar_screen.dart';

void main() {
  testWidgets('every complete entry fits with real fonts on phones and TVs',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final start = DateTime(2026, 12, 3, 6, 26);
    final capture = GlobalKey();
    for (final size in [
      const Size(390, 844),
      const Size(844, 390),
      const Size(1024, 576),
      const Size(1920, 1080),
    ]) {
      tester.view.physicalSize = size;
      for (final morning in [true, false]) {
        final programme =
            morning ? morningAdhkarProgramme : eveningAdhkarProgramme;
        var elapsed = dailyAdhkarIntroDuration;
        for (var index = 0; index < programme.length; index++) {
          final entry = programme[index];
          final now = start.add(elapsed + const Duration(milliseconds: 700));
          await tester.pumpWidget(MaterialApp(
            theme: ThemeData(useMaterial3: true, fontFamily: 'Amiri'),
            home: RepaintBoundary(
              key: capture,
              child: DailyAdhkarScreen(
                status: PrayerScreenStatus(
                  phase: morning
                      ? PrayerScreenPhase.morningAdhkar
                      : PrayerScreenPhase.eveningAdhkar,
                  label: '',
                  prayerId: morning ? 'fajrSecond' : 'asr',
                  startsAt: start,
                  endsAt: start.add(dailyAdhkarScreenDuration(programme)),
                ),
                now: now,
              ),
            ),
          ));
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
          });
          await tester.pump(const Duration(milliseconds: 600));
          final body = find.byKey(const ValueKey('daily-dhikr-text'));
          expect(body, findsOneWidget, reason: '$size, entry $index');
          expect(tester.widget<Text>(body).data,
              index < 4 ? adhkarQuranPassages[index] : entry.text);
          final paragraph =
              tester.renderObject<RenderParagraph>(find.descendant(
            of: body,
            matching: find.byType(RichText),
          ));
          final rect = tester.getRect(body);
          final area = tester
              .getRect(find.byKey(const ValueKey('daily-dhikr-reading-area')));
          expect(rect.top >= area.top - .1, isTrue);
          expect(rect.bottom <= area.bottom + .1, isTrue);
          expect(rect.left >= area.left - .1, isTrue);
          expect(rect.right <= area.right + .1, isTrue);
          final painter = TextPainter(
            text: paragraph.text,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            textScaler: TextScaler.noScaling,
          )..layout(maxWidth: paragraph.size.width);
          expect(painter.height <= paragraph.size.height + .1, isTrue,
              reason: '$size, entry $index clips its final line');
          painter.dispose();
          if (index < 4) {
            final basmala = find.byKey(const ValueKey('daily-dhikr-basmala'));
            expect(basmala, findsOneWidget);
            expect(tester.getRect(basmala).bottom < rect.top, isTrue);
          } else {
            expect(find.text(adhkarBasmala), findsNothing);
          }
          final current = find.byKey(const ValueKey('daily-adhkar-counter'));
          final total = find.byKey(const ValueKey('daily-adhkar-total'));
          if (entry.repetitions > 1) {
            expect(current, findsOneWidget);
            expect(total, findsOneWidget);
            expect(tester.getRect(total).left > tester.getRect(current).right,
                isTrue);
            expect(rect.bottom < tester.getRect(current).top, isTrue,
                reason: '$size, entry $index overlaps the counter');
          } else {
            expect(current, findsNothing);
            expect(total, findsNothing);
          }
          expect(tester.takeException(), isNull, reason: '$size, entry $index');
          // Keep a small representative set of actual Flutter renders.
          if (morning &&
              [0, 1, 7, 12, 21, 24].contains(index) &&
              (size == const Size(1024, 576) || size == const Size(390, 844))) {
            await tester.runAsync(() async {
              final boundary = capture.currentContext!.findRenderObject()
                  as RenderRepaintBoundary;
              final image = await boundary.toImage();
              final bytes =
                  await image.toByteData(format: ui.ImageByteFormat.png);
              final directory =
                  Directory('../../generated-artifacts/adhkar-review')
                    ..createSync(recursive: true);
              File('${directory.path}/adhkar-${size.width.toInt()}-$index.png')
                  .writeAsBytesSync(bytes!.buffer.asUint8List());
              image.dispose();
            });
          }
          elapsed += entry.screenDuration;
        }
      }
    }
  });
}
