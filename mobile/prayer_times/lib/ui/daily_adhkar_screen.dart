import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../models/adhkar_quran.dart';
import '../models/daily_adhkar_programme.dart';
import '../state/prayer_controller.dart';

const _paper = Color(0xFFF6F8EF);
const _paperDeep = Color(0xFFE4EDDE);
const _ink = Color(0xFF124B36);
const _gold = Color(0xFFAA8953);
const _goldLight = Color(0xFFCFB77F);
final _clockRed = Colors.red.shade800;

/// Full-screen morning/evening adhkar: a five-second title, then the
/// approved list played once. Only the wall clock is shown as time.
class DailyAdhkarScreen extends StatefulWidget {
  const DailyAdhkarScreen({required this.status, required this.now, super.key});

  final PrayerScreenStatus status;

  /// The app's corrected clock; sub-second motion is interpolated locally.
  final DateTime now;

  bool get isMorning => status.phase == PrayerScreenPhase.morningAdhkar;

  @override
  State<DailyAdhkarScreen> createState() => _DailyAdhkarScreenState();
}

class _DailyAdhkarScreenState extends State<DailyAdhkarScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _tickerElapsed = Duration.zero;
  late DateTime _anchorNow;
  Duration _anchorTick = Duration.zero;
  bool _fontsReady = false;

  Future<void> _loadFonts() async {
    // Measure only with the real fonts, never a cached fallback measurement.
    for (final font in {
      'Amiri': 'assets/fonts/Amiri-Bold.ttf',
      'UthmanicHafs': 'assets/fonts/UthmanicHafs.otf',
    }.entries) {
      final loader = FontLoader(font.key)..addFont(rootBundle.load(font.value));
      await loader.load();
    }
    if (mounted) setState(() => _fontsReady = true);
  }

  @override
  void initState() {
    super.initState();
    _anchorNow = widget.now;
    _loadFonts();
    _ticker = createTicker((elapsed) {
      setState(() => _tickerElapsed = elapsed);
    })
      ..start();
  }

  @override
  void didUpdateWidget(DailyAdhkarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.now != widget.now) {
      _anchorNow = widget.now;
      _anchorTick = _tickerElapsed;
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  DateTime get _smoothNow {
    var drift = _tickerElapsed - _anchorTick;
    if (drift.isNegative) drift = Duration.zero;
    // Never run ahead of the shared clock by more than one of its ticks.
    if (drift > const Duration(seconds: 1)) drift = const Duration(seconds: 1);
    return _anchorNow.add(drift);
  }

  @override
  Widget build(BuildContext context) {
    if (!_fontsReady) {
      return const ColoredBox(color: _paper);
    }
    final programme =
        widget.isMorning ? morningAdhkarProgramme : eveningAdhkarProgramme;
    var elapsed = _smoothNow.difference(widget.status.startsAt);
    if (elapsed.isNegative) elapsed = Duration.zero;
    final position = dailyAdhkarPositionAt(programme, elapsed);
    final title = widget.isMorning ? 'أذكار الصباح' : 'أذكار المساء';
    final Widget content;
    if (position.intro) {
      content = _IntroView(
        key: const ValueKey('daily-adhkar-intro'),
        title: title,
        elapsed: elapsed,
      );
    } else if (position.finished) {
      content = const SizedBox.shrink(key: ValueKey('daily-adhkar-finished'));
    } else {
      content = _ReadingView(
        key: const ValueKey('daily-adhkar-reading'),
        title: title,
        clock: formatDailyAdhkarClock(widget.now),
        entryIndex: position.entryIndex,
        entry: programme[position.entryIndex],
        position: position,
      );
    }
    return PopScope(
      canPop: false,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Material(
          color: _paper,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                radius: 1.1,
                colors: [Color(0xFFFBFAF4), _paper, _paperDeep],
                stops: [0, .6, 1],
              ),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween(begin: .96, end: 1.0).animate(animation),
                  child: child,
                ),
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Twelve-hour wall clock with English digits, including seconds.
String formatDailyAdhkarClock(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  return '$hour:${value.minute.toString().padLeft(2, '0')}:${value.second.toString().padLeft(2, '0')}';
}

final Map<String, double> _fitCache = {};

/// Largest font size at which [text] fits [size] without clipping.
double fitDhikrFontSize(String text, TextStyle style, Size size,
    {double min = 1, double max = 260}) {
  final key = '$size:$style:$min:$max:$text';
  final cached = _fitCache[key];
  if (cached != null) return cached;
  var low = min;
  var high = math.max(min, max);
  for (var i = 0; i < 18; i++) {
    final mid = (low + high) / 2;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style.copyWith(fontSize: mid)),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
    )..layout(maxWidth: size.width);
    // Leave breathing room for Arabic marks, descent and integer rounding.
    final fits = painter.height <= size.height * .94 &&
        !painter.didExceedMaxLines &&
        painter.computeLineMetrics().every((line) => line.width <= size.width);
    painter.dispose();
    if (fits) {
      low = mid;
    } else {
      high = mid;
    }
  }
  if (_fitCache.length > 200) _fitCache.clear();
  return _fitCache[key] = low;
}

const _verseStyle = TextStyle(
  inherit: false,
  fontFamily: 'Amiri',
  fontWeight: FontWeight.w700,
  color: _ink,
  height: 1.55,
);

class _IntroView extends StatelessWidget {
  const _IntroView({required this.title, required this.elapsed, super.key});

  final String title;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      final unit = math.min(size.width, size.height);
      final textArea = Size(size.width * .76, size.height * .2);
      final fontSize = fitDhikrFontSize(
          title, _verseStyle.copyWith(height: 1.3), textArea,
          max: unit * .15);
      return CustomPaint(
        painter: _OrnamentPainter(unit: unit, intro: true),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StarBand(width: size.width * .5, unit: unit),
              SizedBox(height: unit * .03),
              SizedBox(
                width: textArea.width,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    key: const ValueKey('daily-adhkar-intro-title'),
                    maxLines: 1,
                    style:
                        _verseStyle.copyWith(fontSize: fontSize, height: 1.3),
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
              SizedBox(height: unit * .03),
              _StarBand(width: size.width * .5, unit: unit),
            ],
          ),
        ),
      );
    });
  }
}

class _ReadingView extends StatelessWidget {
  const _ReadingView({
    required this.title,
    required this.clock,
    required this.entryIndex,
    required this.entry,
    required this.position,
    super.key,
  });

  final String title;
  final String clock;
  final int entryIndex;
  final DailyDhikr entry;
  final DailyAdhkarPosition position;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = constraints.biggest;
      final unit = math.min(size.width, size.height);
      final headerHeight = math.min(size.height * .15, unit * .2);
      final footerHeight = entry.salawat
          ? size.height * .29
          : entry.repetitions > 1
              ? math.min(size.height * .17, unit * .19)
              : 0.0;
      final sidePadding = size.width * .05;
      return CustomPaint(
        painter: _OrnamentPainter(unit: unit),
        child: Padding(
          padding: EdgeInsets.all(unit * .035),
          child: Column(
            children: [
              SizedBox(
                height: headerHeight,
                child: Stack(
                  children: [
                    Positioned(
                      right: sidePadding * .1,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: SizedBox(
                          width: size.width * .32,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              clock,
                              key: const ValueKey('daily-adhkar-clock'),
                              textDirection: TextDirection.ltr,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontWeight: FontWeight.w700,
                                color: _clockRed,
                                fontSize: headerHeight * .62,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: const Alignment(-.12, 0),
                      child: _TitleCartouche(
                        title: title,
                        height: headerHeight * .9,
                        maxWidth: size.width * .36,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: sidePadding, vertical: unit * .015),
                  child: _DhikrText(
                    key: ValueKey('daily-dhikr-$entryIndex'),
                    entryIndex: entryIndex,
                    entry: entry,
                    position: position,
                  ),
                ),
              ),
              if (footerHeight > 0)
                SizedBox(
                  height: footerHeight,
                  child: entry.salawat
                      ? _DhikrMotion(
                          entryIndex: entryIndex,
                          position: position,
                          child: _SalawatFrames(unit: unit),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          textDirection: TextDirection.rtl,
                          children: [
                            _RepetitionCounter(
                              label:
                                  '${entry.repetitions} ${entry.repetitions <= 10 ? 'مرات' : 'مرة'}',
                              total: true,
                              value: entry.repetitions,
                              side: footerHeight * .86,
                            ),
                            SizedBox(width: unit * .025),
                            _RepetitionCounter(
                              value: position.repetition,
                              side: footerHeight * .86,
                            ),
                          ],
                        ),
                ),
            ],
          ),
        ),
      );
    });
  }
}

class _DhikrText extends StatelessWidget {
  const _DhikrText(
      {required this.entryIndex,
      required this.entry,
      required this.position,
      super.key});

  final int entryIndex;
  final DailyDhikr entry;
  final DailyAdhkarPosition position;

  @override
  Widget build(BuildContext context) {
    // A short, gentle dip marks every new reading; never flash the background.
    var opacity = 1.0;
    if (position.repetition > 1 && position.stage == DailyDhikrStage.reading) {
      final flash = dailyDhikrFlashDuration.inMilliseconds;
      final t = position.repetitionElapsed.inMilliseconds;
      if (t < flash) {
        final phase = t / flash;
        opacity = phase < .4
            ? 1 - .65 * Curves.easeIn.transform(phase / .4)
            : .35 + .65 * Curves.easeOut.transform((phase - .4) / .6);
      }
    }
    return LayoutBuilder(builder: (context, constraints) {
      final isQuran = entryIndex < adhkarQuranPassages.length;
      final style = isQuran
          ? _verseStyle.copyWith(
              fontFamily: 'UthmanicHafs',
              fontWeight: FontWeight.w400,
              height: 1.65)
          : _verseStyle;
      final text = isQuran ? adhkarQuranPassages[entryIndex] : entry.text;
      // Explicit, matching measurement/render styles prevent inherited Material
      // font spacing and fallback-font metrics from clipping the final line.
      final area = Size(constraints.maxWidth, constraints.maxHeight * .88);
      final basmalaHeight = isQuran ? area.height * .17 : 0.0;
      final gap = isQuran ? area.height * .025 : 0.0;
      final bodyArea = Size(area.width, area.height - basmalaHeight - gap);
      final fontSize =
          fitDhikrFontSize(text, style, bodyArea, max: bodyArea.height * .44);
      return _DhikrMotion(
        entryIndex: entryIndex,
        position: position,
        child: Center(
          child: SizedBox(
            key: const ValueKey('daily-dhikr-reading-area'),
            width: area.width,
            height: area.height,
            child: Opacity(
              opacity: opacity,
              key: const ValueKey('daily-dhikr-flash'),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isQuran) ...[
                    SizedBox(
                      height: basmalaHeight,
                      width: area.width,
                      child: Center(
                        child: Text(
                          adhkarBasmala,
                          key: const ValueKey('daily-dhikr-basmala'),
                          textScaler: TextScaler.noScaling,
                          style: style.copyWith(
                              fontSize: fitDhikrFontSize(adhkarBasmala, style,
                                  Size(area.width, basmalaHeight),
                                  max: math.min(fontSize, basmalaHeight * .7))),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                    SizedBox(height: gap),
                  ],
                  SizedBox(
                    width: bodyArea.width,
                    height: bodyArea.height,
                    child: Center(
                      child: Text(
                        text,
                        key: const ValueKey('daily-dhikr-text'),
                        style: style.copyWith(fontSize: fontSize),
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        softWrap: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// Clip motion to the reading area so it never crosses the clock or counters.
/// Physical directions (not RTL-relative): right, left, bottom, top.
class _DhikrMotion extends StatelessWidget {
  const _DhikrMotion({
    required this.entryIndex,
    required this.position,
    required this.child,
  });

  final int entryIndex;
  final DailyAdhkarPosition position;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      const directions = [
        Offset(1, 0),
        Offset(-1, 0),
        Offset(0, 1),
        Offset(0, -1),
      ];
      final exiting = position.stage == DailyDhikrStage.exiting;
      final direction = directions[(entryIndex + (exiting ? 1 : 0)) % 4];
      final progress = position.motionProgress.clamp(0.0, 1.0);
      final distance = position.stage == DailyDhikrStage.reading
          ? 0.0
          : exiting
              ? Curves.easeInCubic.transform(progress)
              : 1 - Curves.easeOutCubic.transform(progress);
      return ClipRect(
        child: Transform.translate(
          key: const ValueKey('daily-dhikr-entrance'),
          offset: Offset(direction.dx * constraints.maxWidth * distance,
              direction.dy * constraints.maxHeight * distance),
          child: child,
        ),
      );
    });
  }
}

class _TitleCartouche extends StatelessWidget {
  const _TitleCartouche({
    required this.title,
    required this.height,
    required this.maxWidth,
  });

  final String title;
  final double height;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CartouchePainter(),
      child: Container(
        height: height,
        constraints: BoxConstraints(maxWidth: maxWidth),
        padding: EdgeInsets.symmetric(horizontal: height * .42),
        alignment: Alignment.center,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            title,
            key: const ValueKey('daily-adhkar-title'),
            textScaler: TextScaler.noScaling,
            style: _verseStyle.copyWith(fontSize: height * .5, height: 1.25),
          ),
        ),
      ),
    );
  }
}

class _RepetitionCounter extends StatelessWidget {
  const _RepetitionCounter(
      {required this.value,
      required this.side,
      this.label,
      this.total = false});

  final String? label;
  final bool total;
  final int value;
  final double side;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      key: ValueKey(total ? 'daily-adhkar-total' : 'daily-adhkar-counter'),
      dimension: side,
      child: CustomPaint(
        painter: _CounterFramePainter(),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: .7, end: 1.0).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                child: child,
              ),
            ),
            child: SizedBox(
              key: ValueKey(value),
              width: side * .62,
              height: side * .56,
              child: FittedBox(
                child: Text(
                  label ?? '$value',
                  key: ValueKey(total
                      ? 'daily-adhkar-total-value'
                      : 'daily-adhkar-counter-value'),
                  textDirection: total ? TextDirection.rtl : TextDirection.ltr,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontWeight: FontWeight.w700,
                    color: _ink,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SalawatFrames extends StatelessWidget {
  const _SalawatFrames({required this.unit});

  final double unit;

  @override
  Widget build(BuildContext context) {
    Widget frame(String text) => Expanded(
          child: Padding(
            padding: EdgeInsets.all(unit * .012),
            child: CustomPaint(
              painter: _CartouchePainter(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: unit * .09, vertical: unit * .015),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      text,
                      textScaler: TextScaler.noScaling,
                      style: _verseStyle.copyWith(
                          fontSize: unit * .06, height: 1.5),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    return Column(
      key: const ValueKey('daily-adhkar-salawat'),
      children: [
        Expanded(
          child: Row(children: [
            frame(salawatPhrases[0]),
            frame(salawatPhrases[1]),
          ]),
        ),
        Expanded(
          child: Row(children: [
            frame(salawatPhrases[2]),
            frame(salawatPhrases[3]),
          ]),
        ),
      ],
    );
  }
}

class _StarBand extends StatelessWidget {
  const _StarBand({required this.width, required this.unit});

  final double width;
  final double unit;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(width, unit * .06),
        painter: _StarBandPainter(),
      );
}

Path _star(Offset center, double radius, {int points = 8, double inner = .58}) {
  final path = Path();
  for (var i = 0; i < points * 2; i++) {
    final r = i.isEven ? radius : radius * inner;
    final angle = -math.pi / 2 + i * math.pi / points;
    final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
    i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
  }
  return path..close();
}

/// Double gold frame, corner rosettes and faint geometric stars.
class _OrnamentPainter extends CustomPainter {
  _OrnamentPainter({required this.unit, this.intro = false});

  final double unit;
  final bool intro;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = _ink
      ..strokeWidth = math.max(2, unit * .008);
    final faint = Paint()
      ..style = PaintingStyle.stroke
      ..color = _ink.withValues(alpha: .045)
      ..strokeWidth = math.max(.8, unit * .0016);
    // Faint lattice of eight-point stars.
    final step = unit * (intro ? .16 : .2);
    for (var y = step / 2; y < size.height; y += step) {
      for (var x = step / 2; x < size.width; x += step) {
        canvas.drawPath(_star(Offset(x, y), step * .32), faint);
      }
    }
    final outer = unit * .014;
    final inner = unit * .026;
    canvas.drawRect(
        Rect.fromLTWH(
            outer, outer, size.width - outer * 2, size.height - outer * 2),
        line);
    canvas.drawRect(
        Rect.fromLTWH(
            inner, inner, size.width - inner * 2, size.height - inner * 2),
        line..color = _gold.withValues(alpha: .45));
    final fill = Paint()..color = _paper;
    final corner = Paint()
      ..style = PaintingStyle.stroke
      ..color = _ink
      ..strokeWidth = math.max(1.2, unit * .003);
    final radius = unit * (intro ? .07 : .045);
    for (final center in [
      Offset(inner, inner),
      Offset(size.width - inner, inner),
      Offset(inner, size.height - inner),
      Offset(size.width - inner, size.height - inner),
    ]) {
      final star = _star(center, radius);
      canvas.drawPath(star, fill);
      canvas.drawPath(star, corner);
      canvas.drawCircle(center, radius * .28, corner);
    }
    if (intro) {
      final mid = Paint()
        ..style = PaintingStyle.stroke
        ..color = _goldLight
        ..strokeWidth = math.max(1, unit * .0022);
      for (final center in [
        Offset(size.width / 2, inner),
        Offset(size.width / 2, size.height - inner),
        Offset(inner, size.height / 2),
        Offset(size.width - inner, size.height / 2),
      ]) {
        final star = _star(center, radius * .7);
        canvas.drawPath(star, fill);
        canvas.drawPath(star, mid);
      }
    }
  }

  @override
  bool shouldRepaint(_OrnamentPainter oldDelegate) =>
      oldDelegate.unit != unit || oldDelegate.intro != intro;
}

class _StarBandPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = _gold
      ..strokeWidth = 1.4;
    final y = size.height / 2;
    final r = size.height * .42;
    canvas.drawLine(Offset(0, y), Offset(size.width / 2 - r * 1.6, y), paint);
    canvas.drawLine(
        Offset(size.width / 2 + r * 1.6, y), Offset(size.width, y), paint);
    canvas.drawPath(_star(Offset(size.width / 2, y), r), paint);
    canvas.drawPath(_star(Offset(size.width / 2, y), r * .45), paint);
    for (final x in [size.width * .2, size.width * .8]) {
      canvas.drawPath(_star(Offset(x, y), r * .45), paint);
    }
  }

  @override
  bool shouldRepaint(_StarBandPainter oldDelegate) => false;
}

/// Gold cartouche with pointed ends and star finials.
class _CartouchePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final tip = h * .45;
    Path shape(double inset) => Path()
      ..moveTo(inset, h / 2)
      ..lineTo(tip + inset * .4, inset)
      ..lineTo(size.width - tip - inset * .4, inset)
      ..lineTo(size.width - inset, h / 2)
      ..lineTo(size.width - tip - inset * .4, h - inset)
      ..lineTo(tip + inset * .4, h - inset)
      ..close();
    canvas.drawPath(shape(0),
        Paint()..color = const Color(0xFFFBF8EF).withValues(alpha: .92));
    canvas.drawPath(
        shape(0),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = _gold
          ..strokeWidth = math.max(1.2, h * .025));
    canvas.drawPath(
        shape(h * .1),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = _goldLight
          ..strokeWidth = math.max(.8, h * .012));
    final star = Paint()
      ..style = PaintingStyle.stroke
      ..color = _gold
      ..strokeWidth = math.max(1, h * .018);
    for (final x in [tip * .75, size.width - tip * .75]) {
      canvas.drawPath(_star(Offset(x, h / 2), h * .14), star);
    }
  }

  @override
  bool shouldRepaint(_CartouchePainter oldDelegate) => false;
}

/// Square counter frame with an inner rotated square (eight-point motif).
class _CounterFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = size.center(Offset.zero);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = _gold
      ..strokeWidth = math.max(1.2, s * .014);
    final rect =
        Rect.fromCenter(center: center, width: s * .98, height: s * .98);
    canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * .05)),
        Paint()..color = const Color(0xFFF8F3E4));
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * .05)), stroke);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            rect.deflate(s * .06), Radius.circular(s * .03)),
        stroke..color = _goldLight);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: s * .62, height: s * .62),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = _gold.withValues(alpha: .35)
          ..strokeWidth = math.max(1, s * .01));
    canvas.restore();
    final dot = Paint()..color = _gold;
    for (final offset in [
      Offset(center.dx, rect.top),
      Offset(center.dx, rect.bottom),
      Offset(rect.left, center.dy),
      Offset(rect.right, center.dy),
    ]) {
      canvas.drawPath(_star(offset, s * .04, points: 4, inner: .45), dot);
    }
  }

  @override
  bool shouldRepaint(_CounterFramePainter oldDelegate) => false;
}
