import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/daily_adhkar_programme.dart';

void main() {
  test('morning programme matches the approved order and timings', () {
    expect(morningAdhkarProgramme, hasLength(25));
    expect(
      morningAdhkarProgramme.map((e) => e.repetitionMilliseconds / 1000),
      [
        28,
        10,
        12,
        13,
        23,
        7,
        17,
        15,
        11,
        8,
        7,
        7,
        22,
        15,
        7,
        7,
        7,
        13,
        13,
        7,
        6,
        1.25,
        2,
        5,
        60
      ],
    );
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
      1
    ]);
    expect(dailyAdhkarProgrammeDuration(morningAdhkarProgramme),
        const Duration(seconds: 1369));
    expect(dailyAdhkarScreenDuration(morningAdhkarProgramme),
        const Duration(minutes: 22, seconds: 54));
    expect(morningAdhkarProgramme.last.salawat, isTrue);
  });

  test('evening programme is its own list with the approved timings', () {
    expect(eveningAdhkarProgramme, hasLength(24));
    expect(
      eveningAdhkarProgramme.map((e) => e.repetitionMilliseconds / 1000),
      [
        28,
        10,
        12,
        13,
        23,
        7,
        17,
        15,
        11,
        8,
        7,
        7,
        5,
        22,
        15,
        7,
        7,
        7,
        13,
        13,
        1.25,
        2,
        5,
        60
      ],
    );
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
      1
    ]);
    expect(dailyAdhkarScreenDuration(eveningAdhkarProgramme),
        const Duration(minutes: 22, seconds: 42));
    expect(
        eveningAdhkarProgramme[4].text, startsWith('أمسينا وأمسى الملك لله'));
    expect(eveningAdhkarProgramme.any((e) => e.text.contains('عدد خلقه')),
        isFalse);
    expect(eveningAdhkarProgramme.any((e) => e.text.contains('علما نافعا')),
        isFalse);
  });

  test('position steps through intro, repetitions and the end exactly', () {
    final p = morningAdhkarProgramme;
    expect(dailyAdhkarPositionAt(p, const Duration(seconds: 4)).intro, isTrue);
    var at = dailyAdhkarPositionAt(p, const Duration(seconds: 5));
    expect([at.entryIndex, at.repetition], [0, 1]);
    at = dailyAdhkarPositionAt(
        p, const Duration(seconds: 32, milliseconds: 999));
    expect([at.entryIndex, at.repetition], [0, 1]);
    at = dailyAdhkarPositionAt(p, const Duration(seconds: 33));
    expect([at.entryIndex, at.repetition], [1, 1]);
    at = dailyAdhkarPositionAt(p, const Duration(seconds: 43));
    expect([at.entryIndex, at.repetition], [1, 2]);
    expect(at.repetitionElapsed, Duration.zero);
    at = dailyAdhkarPositionAt(p, const Duration(seconds: 1374 - 61));
    expect(at.entryIndex, 23);
    expect(at.repetition, 100);
    at = dailyAdhkarPositionAt(p, const Duration(seconds: 1374 - 1));
    expect(p[at.entryIndex].salawat, isTrue);
    expect(dailyAdhkarPositionAt(p, const Duration(seconds: 1374)).finished,
        isTrue);
  });

  test('every repetition retains the approved complete reading interval', () {
    for (final entry in [
      ...morningAdhkarProgramme,
      ...eveningAdhkarProgramme
    ]) {
      expect(entry.totalDuration, entry.repetitionDuration * entry.repetitions);
    }
  });
}
