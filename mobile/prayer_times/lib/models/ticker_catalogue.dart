import 'daily_adhkar_programme.dart';
import 'dua_rotation.dart';
import 'evening_adhkar.dart';
import 'image_hadith_catalogue.dart';
import 'morning_adhkar.dart';
import 'pdf_hadith_catalogue.dart';

/// Every bundled asset whose texts feed the bottom ticker.
const tickerSourceAssets = [
  'assets/data/dua-ticker.json',
  'assets/data/dashboard-hadiths.json',
  'assets/data/daily-hadiths-from-images.json',
  'assets/data/abu-hurayra-50-hadiths.json',
  'assets/data/pdf-hadiths-100.json',
  'assets/data/pdf-hadiths-600.json',
  'assets/data/ramadan-hadiths.json',
  'assets/data/adhan-hadiths.json',
  'assets/data/adhan-explanations.json',
  'assets/data/post-prayer-adhkar.json',
  'assets/data/morning-adhkar.txt',
  'assets/data/evening-adhkar.txt',
];

String _singleLine(String text) =>
    text.replaceAll(RegExp(r'\s*\n\s*'), ' ').replaceAll(RegExp(r' {2,}'), ' ').trim();

String _withSource(Map entry) {
  final text = entry['text'] as String;
  final source = entry['source'];
  if (source is String && source.trim().isNotEmpty && !text.contains(source)) {
    return '$text ($source)';
  }
  return text;
}

List<Map> _entries(Object? value, [String key = 'entries']) {
  if (value is! Map || value[key] is! List) {
    throw FormatException('Ticker source is missing "$key".');
  }
  return (value[key] as List).cast<Map>();
}

/// Builds the ticker from all hadiths, adhkar, sayings and supplications in
/// the app. Identical texts from several sources appear once, so no wording
/// gets extra weight; every different text is kept in full.
DuaCatalogue buildFullTickerCatalogue(Map<String, Object?> sources) {
  Object? source(String path) {
    if (!sources.containsKey(path)) {
      throw FormatException('Ticker source $path was not loaded.');
    }
    return sources[path];
  }

  final original = DuaCatalogue.fromJson(source('assets/data/dua-ticker.json'));
  final dashboard = source('assets/data/dashboard-hadiths.json');
  final post = _entries(source('assets/data/post-prayer-adhkar.json'));
  final texts = <String>[
    for (final key in ['ordered', 'friday', 'fridayAdditional', 'random'])
      for (final entry in _entries(dashboard, key)) _withSource(entry),
    for (final entry in parseImageHadithCatalogue(
        (source('assets/data/daily-hadiths-from-images.json') as Map)
            .cast<String, dynamic>()))
      _withSource(entry),
    for (final entry
        in _entries(source('assets/data/abu-hurayra-50-hadiths.json')))
      _withSource(entry),
    for (final count in [100, 600])
      for (final entry in parsePdfHadithCatalogue(
          source('assets/data/pdf-hadiths-$count.json'), count))
        entry['text'] as String,
    for (final path in [
      'assets/data/ramadan-hadiths.json',
      'assets/data/adhan-hadiths.json',
      'assets/data/adhan-explanations.json',
    ])
      for (final entry in _entries(source(path))) entry['text'] as String,
    for (final entry in post) ...[
      entry['text'] as String,
      if (entry['boardText'] is String) entry['boardText'] as String,
    ],
    for (final entry
        in parseMorningAdhkar(source('assets/data/morning-adhkar.txt') as String))
      entry['text'] as String,
    for (final entry
        in parseEveningAdhkar(source('assets/data/evening-adhkar.txt') as String))
      entry['text'] as String,
    for (final entry in [...morningAdhkarProgramme, ...eveningAdhkarProgramme])
      entry.text,
    ...salawatPhrases,
  ];

  final seen = <String>{};
  final groups = <DuaGroup>[];
  for (final group in original.groups) {
    for (var i = 0; i < group.texts.length; i++) {
      final text = _singleLine(group.displayAt(i));
      if (seen.add(text)) groups.add(DuaGroup([text]));
    }
  }
  for (final raw in texts) {
    final text = _singleLine(raw);
    if (text.isNotEmpty && seen.add(text)) groups.add(DuaGroup([text]));
  }
  return DuaCatalogue(interval: original.interval, groups: groups);
}
