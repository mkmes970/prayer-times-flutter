/// The approved morning and evening adhkar programmes, in the order and with
/// the per-repetition reading time supplied by the mosque administration.
///
/// Timing is kept internal: the screens never display durations or countdowns.
library;

class DailyDhikr {
  const DailyDhikr({
    required this.text,
    required this.repetitions,
    required this.repetitionMilliseconds,
    this.salawat = false,
  });

  final String text;
  final int repetitions;
  final int repetitionMilliseconds;

  /// The closing minute: four ornate phrases replace the repetition counter.
  final bool salawat;

  Duration get repetitionDuration =>
      Duration(milliseconds: repetitionMilliseconds);
  Duration get totalDuration =>
      Duration(milliseconds: repetitions * repetitionMilliseconds);

  /// Reading time is never shortened by entry/exit motion.
  Duration get screenDuration =>
      dailyDhikrEntranceDuration + totalDuration + dailyDhikrExitDuration;
}

const dailyAdhkarIntroDuration = Duration(seconds: 5);
const dailyDhikrEntranceDuration = Duration(milliseconds: 550);
const dailyDhikrExitDuration = Duration(milliseconds: 400);
const dailyDhikrFlashDuration = Duration(milliseconds: 180);

const salawatPhrases = [
  'أَكْثِرْ مِنَ الصَّلَاةِ وَالسَّلَامِ عَلَيْهِ ﷺ',
  'عَطِّرْ لِسَانَكَ بِالصَّلَاةِ عَلَى النَّبِيِّ ﷺ',
  'صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ ﷺ',
  'وَاصِلِ الصَّلَاةَ وَالسَّلَامَ عَلَيْهِ ﷺ',
];

const _ayatAlKursi =
    'اللَّهُ لَا إِلَهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ، لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ، لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ، مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ، يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ، وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ، وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ، وَلَا يَئُودُهُ حِفْظُهُمَا، وَهُوَ الْعَلِيُّ الْعَظِيمُ';
const _ikhlas =
    'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ قُلْ هُوَ اللَّهُ أَحَدٌ اللَّهُ الصَّمَدُ لَمْ يَلِدْ وَلَمْ يُولَدْ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ';
const _falaq =
    'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ مِنْ شَرِّ مَا خَلَقَ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ';
const _nas =
    'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ قُلْ أَعُوذُ بِرَبِّ النَّاسِ مَلِكِ النَّاسِ إِلَهِ النَّاسِ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ مِنَ الْجِنَّةِ وَالنَّاسِ';
const _sayyidIstighfar =
    'اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي، فاغفر لي، فإنه لا يغفر الذنوب إلا أنت';
const _afini =
    'اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت';
const _kufr =
    'اللهم إني أعوذ بك من الكفر، والفقر، وأعوذ بك من عذاب القبر، لا إله إلا أنت';
const _hasbi = 'حسبي الله لا إله إلا هو، عليه توكلت، وهو رب العرش العظيم';
const _afw =
    'اللهم إني أسألك العفو والعافية في الدنيا والآخرة، اللهم إني أسألك العفو والعافية في ديني ودنياي وأهلي ومالي، اللهم استر عوراتي، وآمن روعاتي، اللهم احفظني من بين يدي، ومن خلفي، وعن يميني، وعن شمالي، ومن فوقي، وأعوذ بعظمتك أن أغتال من تحتي';
const _alimGhayb =
    'اللهم عالم الغيب والشهادة فاطر السماوات والأرض، رب كل شيء ومليكه، أشهد أن لا إله إلا أنت، أعوذ بك من شر نفسي، ومن شر الشيطان وشركه، وأن أقترف على نفسي سوءا أو أجره إلى مسلم';
const _bismillah =
    'بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم';
const _raditu =
    'رضيت بالله ربا، وبالإسلام دينا، وبمحمد صلى الله عليه وسلم نبيا';
const _yaHayy =
    'يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين';
const _subhan = 'سبحان الله وبحمده';
const _astaghfir = 'أستغفر الله وأتوب إليه';
const _tahlil =
    'لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير';
const _salawat = 'اللهم صل وسلم على نبينا محمد';

DailyDhikr _d(String text, int repetitions, int milliseconds) => DailyDhikr(
    text: text, repetitions: repetitions, repetitionMilliseconds: milliseconds);

final morningAdhkarProgramme = List<DailyDhikr>.unmodifiable([
  _d(_ayatAlKursi, 1, 23000),
  _d(_ikhlas, 3, 9000),
  _d(_falaq, 3, 10000),
  _d(_nas, 3, 10000),
  _d('أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، رب أسألك خير ما في هذا اليوم وخير ما بعده، وأعوذ بك من شر ما في هذا اليوم وشر ما بعده، رب أعوذ بك من الكسل وسوء الكبر، رب أعوذ بك من عذاب في النار وعذاب في القبر',
      1, 21000),
  _d('اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور', 1, 6000),
  _d(_sayyidIstighfar, 1, 15000),
  _d('اللهم إني أصبحت أشهدك وأشهد حملة عرشك، وملائكتك وجميع خلقك، أنك أنت الله لا إله إلا أنت وحدك لا شريك لك، وأن محمدا عبدك ورسولك',
      4, 12000),
  _d('اللهم ما أصبح بي من نعمة أو بأحد من خلقك فمنك وحدك لا شريك لك، فلك الحمد ولك الشكر',
      1, 8000),
  _d(_afini, 3, 7000),
  _d(_kufr, 3, 6000),
  _d(_hasbi, 7, 6000),
  _d(_afw, 1, 17000),
  _d(_alimGhayb, 1, 14000),
  _d(_bismillah, 3, 6000),
  _d(_raditu, 3, 6000),
  _d(_yaHayy, 1, 7000),
  _d('أصبحنا وأصبح الملك لله رب العالمين، اللهم إني أسألك خير هذا اليوم: فتحه، ونصره، ونوره، وبركته، وهداه، وأعوذ بك من شر ما فيه وشر ما بعده',
      1, 12000),
  _d('أصبحنا على فطرة الإسلام، وعلى كلمة الإخلاص، وعلى دين نبينا محمد - صلى الله عليه وسلم -، وعلى ملة أبينا إبراهيم، حنيفا مسلما وما كان من المشركين',
      1, 12000),
  _d('سبحان الله وبحمده، عدد خلقه، ورضا نفسه، وزنة عرشه، ومداد كلماته', 3,
      6000),
  _d('اللهم إني أسألك علما نافعا، ورزقا طيبا، وعملا متقبلا', 1, 5000),
  _d(_subhan, 100, 1250),
  _d(_astaghfir, 100, 1500),
  _d(_tahlil, 100, 6000),
  const DailyDhikr(
      text: _salawat,
      repetitions: 1,
      repetitionMilliseconds: 61000,
      salawat: true),
]);

final eveningAdhkarProgramme = List<DailyDhikr>.unmodifiable([
  _d(_ayatAlKursi, 1, 23000),
  _d(_ikhlas, 3, 9000),
  _d(_falaq, 3, 10000),
  _d(_nas, 3, 10000),
  _d('أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، رب أسألك خير ما في هذه الليلة وخير ما بعدها، وأعوذ بك من شر ما في هذه الليلة وشر ما بعدها، رب أعوذ بك من الكسل وسوء الكبر، رب أعوذ بك من عذاب في النار وعذاب في القبر',
      1, 21000),
  _d('اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير', 1, 6000),
  _d(_sayyidIstighfar, 1, 15000),
  _d('اللهم إني أمسيت أشهدك وأشهد حملة عرشك، وملائكتك وجميع خلقك، أنك أنت الله لا إله إلا أنت وحدك لا شريك لك، وأن محمدا عبدك ورسولك',
      4, 12000),
  _d('اللهم ما أمسى بي من نعمة أو بأحد من خلقك فمنك وحدك لا شريك لك، فلك الحمد ولك الشكر',
      1, 8000),
  _d(_afini, 3, 7000),
  _d(_kufr, 3, 6000),
  _d(_hasbi, 7, 6000),
  _d('أعوذ بكلمات الله التامات من شر ما خلق', 3, 4000),
  _d(_afw, 1, 17000),
  _d(_alimGhayb, 1, 14000),
  _d(_bismillah, 3, 6000),
  _d(_raditu, 3, 6000),
  _d(_yaHayy, 1, 7000),
  _d('أمسينا وأمسى الملك لله رب العالمين، اللهم إني أسألك خير هذه الليلة: فتحها، ونصرها، ونورها، وبركتها، وهداها، وأعوذ بك من شر ما فيها وشر ما بعدها',
      1, 12000),
  _d('أمسينا على فطرة الإسلام، وعلى كلمة الإخلاص، وعلى دين نبينا محمد - صلى الله عليه وسلم -، وعلى ملة أبينا إبراهيم، حنيفا مسلما وما كان من المشركين',
      1, 12000),
  _d(_subhan, 100, 1250),
  _d(_astaghfir, 100, 1500),
  _d(_tahlil, 100, 6000),
  const DailyDhikr(
      text: _salawat,
      repetitions: 1,
      repetitionMilliseconds: 61000,
      salawat: true),
]);

Duration dailyAdhkarProgrammeDuration(List<DailyDhikr> programme) =>
    programme.fold(Duration.zero, (sum, entry) => sum + entry.totalDuration);

/// Includes all entry/exit motion, in addition to the full reading intervals.
Duration dailyAdhkarScreenDuration(List<DailyDhikr> programme) =>
    dailyAdhkarIntroDuration +
    programme.fold(Duration.zero, (sum, entry) => sum + entry.screenDuration);

enum DailyDhikrStage { entering, reading, exiting }

/// Where the screen is at [elapsed] since the start of the introduction.
class DailyAdhkarPosition {
  const DailyAdhkarPosition._({
    required this.intro,
    required this.finished,
    this.entryIndex = -1,
    this.repetition = 0,
    this.entryElapsed = Duration.zero,
    this.repetitionElapsed = Duration.zero,
    this.stage = DailyDhikrStage.reading,
    this.motionProgress = 1,
  });

  final bool intro;
  final bool finished;
  final int entryIndex;

  /// One-based repetition number shown in the counter.
  final int repetition;
  final Duration entryElapsed;
  final Duration repetitionElapsed;
  final DailyDhikrStage stage;
  final double motionProgress;
}

DailyAdhkarPosition dailyAdhkarPositionAt(
    List<DailyDhikr> programme, Duration elapsed) {
  if (elapsed < dailyAdhkarIntroDuration) {
    return const DailyAdhkarPosition._(intro: true, finished: false);
  }
  var remaining = elapsed - dailyAdhkarIntroDuration;
  for (var index = 0; index < programme.length; index++) {
    final entry = programme[index];
    if (remaining < entry.screenDuration) {
      final readingElapsed = remaining - dailyDhikrEntranceDuration;
      final entering = readingElapsed.isNegative;
      final exiting = readingElapsed >= entry.totalDuration;
      final safeReading = entering
          ? Duration.zero
          : exiting
              ? entry.totalDuration - const Duration(microseconds: 1)
              : readingElapsed;
      final repetitionIndex =
          safeReading.inMilliseconds ~/ entry.repetitionMilliseconds;
      return DailyAdhkarPosition._(
        intro: false,
        finished: false,
        entryIndex: index,
        repetition: repetitionIndex + 1,
        entryElapsed: remaining,
        repetitionElapsed: Duration(
            milliseconds: safeReading.inMilliseconds -
                repetitionIndex * entry.repetitionMilliseconds),
        stage: entering
            ? DailyDhikrStage.entering
            : exiting
                ? DailyDhikrStage.exiting
                : DailyDhikrStage.reading,
        motionProgress: entering
            ? remaining.inMicroseconds /
                dailyDhikrEntranceDuration.inMicroseconds
            : exiting
                ? (readingElapsed - entry.totalDuration).inMicroseconds /
                    dailyDhikrExitDuration.inMicroseconds
                : 1,
      );
    }
    remaining -= entry.screenDuration;
  }
  return const DailyAdhkarPosition._(intro: false, finished: true);
}
