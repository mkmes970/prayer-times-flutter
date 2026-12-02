import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times/models/daily_adhkar_programme.dart';
import 'package:prayer_times/models/ticker_catalogue.dart';

void main() {
  test('ticker includes every hadith, dhikr and saying exactly once', () {
    final sources = <String, Object?>{
      for (final path in tickerSourceAssets)
        path: path.endsWith('.json')
            ? jsonDecode(File(path).readAsStringSync())
            : File(path).readAsStringSync(),
    };
    final texts = [
      for (final group in buildFullTickerCatalogue(sources).groups)
        ...group.texts
    ];
    expect(texts.toSet().length, texts.length);
    expect(texts.any((t) => t.contains('\n')), isFalse);
    bool has(String fragment) => texts.any((t) => t.contains(fragment));

    String first(String path, [String key = 'entries']) {
      final value = (sources[path] as Map)[key] as List;
      final text = (value.first is List)
          ? (value.first as List)[3] as String
          : (value.first as Map)['text'] as String;
      return text.split('\n').first.trim().replaceAll(RegExp(r' {2,}'), ' ').substring(0, 25);
    }

    for (final path in tickerSourceAssets.where((p) =>
        p.endsWith('.json') &&
        !p.contains('dua-ticker') &&
        !p.contains('dashboard'))) {
      expect(has(first(path)), isTrue, reason: path);
    }
    for (final key in ['ordered', 'friday', 'fridayAdditional', 'random']) {
      expect(has(first('assets/data/dashboard-hadiths.json', key)), isTrue,
          reason: key);
    }
    final duas = sources['assets/data/dua-ticker.json'] as Map;
    expect(has((duas['supplications'] as List).last as String), isTrue);
    expect(has((duas['independent_quotes'] as List).first as String), isTrue);
    for (final entry in [...morningAdhkarProgramme, ...eveningAdhkarProgramme]) {
      expect(texts, contains(entry.text));
    }
    for (final phrase in salawatPhrases) {
      expect(texts, contains(phrase));
    }
    for (final path in ['assets/data/morning-adhkar.txt', 'assets/data/evening-adhkar.txt']) {
      final firstLine = (sources[path] as String).trim().split('\n').first.trim();
      expect(has(firstLine), isTrue, reason: path);
    }
    // Far larger than the previous dua + 600-hadith ticker.
    expect(texts.length, greaterThan(1200));
  });
}
