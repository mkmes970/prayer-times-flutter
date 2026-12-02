import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/dua_rotation.dart';
import 'package:prayer_times/models/hadith_rotation.dart';
import 'package:prayer_times/models/image_hadith_catalogue.dart';
import 'package:prayer_times/models/pdf_hadith_catalogue.dart';
import 'package:prayer_times/ui/dua_ticker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Object? read(String file) => jsonDecode(File('assets/data/$file').readAsStringSync());
  List<Map<String, dynamic>> added(int count) =>
      parsePdfHadithCatalogue(read('pdf-hadiths-$count.json'), count);

  for (final count in [100, 600]) {
    test('repairs split honorifics in the $count-hadith collection', () {
      final source = ((read('pdf-hadiths-$count.json') as Map)['entries'] as List)
          .cast<Map<String, dynamic>>();
      final corrected = added(count);
      for (var i = 0; i < source.length; i++) {
        final original = source[i]['text'] as String;
        expect(corrected[i], {
          ...source[i],
          'text': normalizeHadithText(original),
        });
      }

      int sourceCount(RegExp pattern) => source
          .where((entry) => pattern.hasMatch(entry['text'] as String))
          .length;
      expect(sourceCount(RegExp(r'عنه\s+ا')), count == 100 ? 9 : 41);
      expect(sourceCount(RegExp(r'عنه\s+م\s+ا')), count == 100 ? 0 : 88);
      expect(sourceCount(RegExp(r'عنهم\s+ا')), count == 100 ? 12 : 0);

      for (final entry in corrected) {
        final text = entry['text'] as String;
        expect(text, isNot(matches(RegExp(r'عنه\s+ا'))));
        expect(text, isNot(matches(RegExp(r'عنه\s+م\s+ا'))));
        expect(text, isNot(matches(RegExp(r'عنهم\s+ا'))));
      }
      // Normalizing must not mutate the source transcription in memory.
      expect(source.length, count);
    });
  }

  for (final count in [100, 600]) {
    test('$count complete numbered source entries retain narrators and attribution', () async {
      final entries = added(count);
      final bundled = parsePdfHadithCatalogue(jsonDecode(
        await rootBundle.loadString('assets/data/pdf-hadiths-$count.json')), count);
      expect(bundled, entries);
      for (var i = 0; i < count; i++) {
        final entry = entries[i];
        final text = entry['text'] as String;
        expect(entry['number'], i + 1);
        expect(text, matches(RegExp(r'^(عن |عبد الله)')));
        expect(text, contains('«'));
        expect(text, matches(RegExp(r'متفق عليه|البخاري|مسلم|رواه مالك')));
        expect(text, isNot(matches(RegExp('[\uE000-\uF8FF\uFFFD]'))));
        expect(text, isNot(contains('المستوى')));
        expect(text, isNot(contains('المنهج المقترح')));
        expect(entry['pages'], isNotEmpty);
      }
    });
  }

  test('1152 entries share one random pool including all similar narrations', () {
    final dashboard = read('dashboard-hadiths.json') as Map;
    List<Map<String, dynamic>> list(String key) =>
        (dashboard[key] as List).cast<Map<String, dynamic>>();
    List<Map<String, dynamic>> external(String file) =>
        ((read(file) as Map)['entries'] as List).cast<Map<String, dynamic>>();
    final rotation = HadithRotation(
      ordered: list('ordered'),
      randomHadiths: [
        ...list('random'),
        ...parseImageHadithCatalogue(
          (read('daily-hadiths-from-images.json') as Map).cast<String, dynamic>()),
        ...external('abu-hurayra-50-hadiths.json'),
        ...added(100),
        ...added(600),
      ],
      fridayHadiths: [...list('friday'), ...list('fridayAdditional')],
      ramadanHadiths: external('ramadan-hadiths.json'),
      random: Random(794),
    );
    final seen = <Map<String, dynamic>>{};
    for (var i = 0; i < 1152; i++) {
      expect(seen.add(rotation.current), isTrue);
      rotation.advance();
    }
    expect(seen.length, 1152);
    expect(seen.where((entry) => entry['pages'] is List).length, 700);
  });

  test('ticker keeps every original quotation and both PDF books', () async {
    final original = DuaCatalogue.fromJson(read('dua-ticker.json'));
    final rotation = await loadDuaRotation();
    final texts = {
      for (final group in rotation.catalogue.groups) group.texts.single,
    };
    for (final group in original.groups) {
      for (var i = 0; i < group.texts.length; i++) {
        expect(texts, contains(group.displayAt(i)));
      }
    }
    for (final entry in [...added(600), ...added(100)]) {
      expect(texts, contains(entry['text']));
    }
    final count = rotation.catalogue.groups.length;
    final actualTexts = <String>[];
    for (var i = 0; i < count; i++) {
      expect(rotation.group.texts.length, 1,
        reason: 'Each quotation must shuffle individually, not as an author block.');
      actualTexts.add(rotation.current);
      rotation.next();
    }
    expect(actualTexts.toSet().length, count,
        reason: 'A full cycle shows every ticker text exactly once.');
  });

  test('cross-page continuations include their ending and original attribution', () {
    final entries = added(600);
    final continuations = entries.where((entry) => (entry['pages'] as List).length > 1);
    expect(continuations.map((e) => e['number']),
      [519, 533, 542, 551, 560, 569, 586, 590, 597]);
    expect(entries[532]['text'], contains('فهجرته إلى ما هاجر إليه» متفق عليه'));
    expect(entries[596]['text'], contains('ليس لها ريح وطعمها مر» متفق عليه'));
    expect(entries[599]['text'], contains('وزنة عرشه، ومداد كلماته» رواه مسلم'));
    // Preserve the book's actual attribution, not the introduction's claim
    // that every entry is necessarily from the two Sahih collections.
    expect(entries[368]['text'], endsWith('رواه مالك'));
  });
}
