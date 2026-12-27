import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/daily_adhkar_programme.dart';

void main() {
  test('all approved reading intervals and repetition counts are exact', () {
    expect(morningAdhkarProgramme.map((e) => e.repetitionMilliseconds), [
      23000,
      9000,
      10000,
      10000,
      21000,
      6000,
      15000,
      12000,
      8000,
      7000,
      6000,
      6000,
      17000,
      14000,
      6000,
      6000,
      7000,
      12000,
      12000,
      6000,
      5000,
      1250,
      1500,
      6000,
      61000,
    ]);
    expect(eveningAdhkarProgramme.map((e) => e.repetitionMilliseconds), [
      23000,
      9000,
      10000,
      10000,
      21000,
      6000,
      15000,
      12000,
      8000,
      7000,
      6000,
      6000,
      4000,
      17000,
      14000,
      6000,
      6000,
      7000,
      12000,
      12000,
      1250,
      1500,
      6000,
      61000,
    ]);
    expect(morningAdhkarProgramme.map((e) => e.repetitions), [
      1,
      3,
      3,
      3,
      1,
      1,
      1,
      4,
      1,
      3,
      3,
      7,
      1,
      1,
      3,
      3,
      1,
      1,
      1,
      3,
      1,
      100,
      100,
      100,
      1,
    ]);
    expect(eveningAdhkarProgramme.map((e) => e.repetitions), [
      1,
      3,
      3,
      3,
      1,
      1,
      1,
      4,
      1,
      3,
      3,
      7,
      3,
      1,
      1,
      3,
      3,
      1,
      1,
      1,
      100,
      100,
      100,
      1,
    ]);
    expect(morningAdhkarProgramme[4].text, startsWith('أصبحنا'));
    expect(eveningAdhkarProgramme[4].text, startsWith('أمسينا'));
    expect(eveningAdhkarProgramme.any((e) => e.text.contains('عدد خلقه')),
        isFalse);
    expect(eveningAdhkarProgramme.any((e) => e.text.contains('علما نافعا')),
        isFalse);
    expect(morningAdhkarProgramme.last.salawat, isTrue);
    expect(eveningAdhkarProgramme.last.salawat, isTrue);
  });

  test('every entry preserves full reading time outside entrance and exit', () {
    for (final programme in [morningAdhkarProgramme, eveningAdhkarProgramme]) {
      var start = dailyAdhkarIntroDuration;
      expect(
          dailyAdhkarPositionAt(
                  programme, start - const Duration(microseconds: 1))
              .intro,
          isTrue);
      for (var index = 0; index < programme.length; index++) {
        final entry = programme[index];
        var at = dailyAdhkarPositionAt(programme, start);
        expect(at.entryIndex, index);
        expect(at.stage, DailyDhikrStage.entering);
        expect(at.motionProgress, 0);
        expect(at.repetitionElapsed, Duration.zero);
        final readingStart = start + dailyDhikrEntranceDuration;
        for (var repetition = 1;
            repetition <= entry.repetitions;
            repetition++) {
          final time =
              readingStart + entry.repetitionDuration * (repetition - 1);
          at = dailyAdhkarPositionAt(programme, time);
          expect(at.stage, DailyDhikrStage.reading);
          expect(at.repetition, repetition);
          expect(at.repetitionElapsed, Duration.zero);
          at = dailyAdhkarPositionAt(
              programme,
              time +
                  entry.repetitionDuration -
                  const Duration(microseconds: 1));
          expect(at.stage, DailyDhikrStage.reading);
          expect(at.repetition, repetition);
        }
        at = dailyAdhkarPositionAt(
            programme, readingStart + entry.totalDuration);
        expect(at.stage, DailyDhikrStage.exiting);
        expect(at.repetition, entry.repetitions);
        expect(at.motionProgress, 0);
        start += entry.screenDuration;
      }
      expect(start, dailyAdhkarScreenDuration(programme));
      expect(dailyAdhkarPositionAt(programme, start).finished, isTrue);
      expect(
          dailyAdhkarScreenDuration(programme),
          dailyAdhkarIntroDuration +
              dailyAdhkarProgrammeDuration(programme) +
              (dailyDhikrEntranceDuration + dailyDhikrExitDuration) *
                  programme.length);
    }
  });
}
