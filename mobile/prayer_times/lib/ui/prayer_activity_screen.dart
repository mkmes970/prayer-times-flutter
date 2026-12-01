import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../state/prayer_controller.dart';
import '../services/countdown_format.dart';
import 'post_prayer_adhkar.dart';

const _activityBeige = Color(0xFFF4E7C5);
const _activityInk = Color(0xFF173E2B);
const _phoneReminder = Color(0xFFC62828);

class PrayerActivityScreen extends StatelessWidget {
  const PrayerActivityScreen({
    required this.status,
    required this.now,
    this.iqamaNoticeEnabled = false,
    super.key,
  });

  final PrayerScreenStatus status;
  final DateTime now;
  final bool iqamaNoticeEnabled;

  bool get _isBlack =>
      status.phase == PrayerScreenPhase.prayerBlackout ||
      status.phase == PrayerScreenPhase.fridayBlackout;

  bool get _isAdhanAnnouncement =>
      status.phase == PrayerScreenPhase.fridayKhutbah;

  bool get _isDailyAdhkarImage =>
      status.phase == PrayerScreenPhase.morningAdhkarImage ||
      status.phase == PrayerScreenPhase.eveningAdhkarImage;

  @override
  Widget build(BuildContext context) {
    if (_isDailyAdhkarImage) {
      final isMorning = status.phase == PrayerScreenPhase.morningAdhkarImage;
      final milliseconds = status.remainingAt(now).inMilliseconds;
      final remainingSeconds =
          (milliseconds + Duration.millisecondsPerSecond - 1) ~/
              Duration.millisecondsPerSecond;
      final clock = _format12HourClock(now);
      return PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: const Color(0xFFF6F1E4),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final scale = math
                    .min(constraints.maxWidth / 1024,
                        constraints.maxHeight / 465)
                    .clamp(.65, 1.3)
                    .toDouble();
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      key: const ValueKey('daily-adhkar-artwork-position'),
                      alignment: Alignment.bottomCenter,
                      child: Image.asset(
                        isMorning
                            ? 'assets/images/morning-adhkar.webp'
                            : 'assets/images/evening-adhkar.webp',
                        key: ValueKey(isMorning
                            ? 'morning-adhkar-image'
                            : 'evening-adhkar-image'),
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        cacheWidth: (constraints.maxWidth *
                                MediaQuery.devicePixelRatioOf(context) *
                                1.5)
                            .round()
                            .clamp(1, 7680),
                      ),
                    ),
                    Positioned(
                      top: 8 * scale,
                      right: 10 * scale,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10 * scale,
                          vertical: 4 * scale,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .88),
                          border: Border.all(
                            color: const Color(0xFFB8954A),
                            width: scale,
                          ),
                          borderRadius: BorderRadius.circular(10 * scale),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          textDirection: TextDirection.rtl,
                          children: [
                            Text(
                              clock,
                              key: const ValueKey('daily-adhkar-clock'),
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: Colors.red.shade800,
                                fontSize: 22 * scale,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            SizedBox(width: 12 * scale),
                            Text(
                              formatCountdownDuration(
                                Duration(seconds: remainingSeconds),
                              ),
                              key: const ValueKey('daily-adhkar-countdown'),
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: Colors.red.shade800,
                                fontSize: 22 * scale,
                                fontWeight: FontWeight.w800,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    }
    if (status.phase == PrayerScreenPhase.iqamaCountdown &&
        iqamaNoticeEnabled) {
      return _IqamaNoticeScreen(status: status, now: now);
    }
    if (status.phase == PrayerScreenPhase.ramadanTaraweeh ||
        status.phase == PrayerScreenPhase.ramadanQiyam) {
      return _BlackPrayerScreen(title: status.label, now: now);
    }
    if (status.phase == PrayerScreenPhase.prayerBlackout) {
      return _BlackPrayerScreen(title: 'الصلاة قائمة', now: now);
    }
    if (status.phase == PrayerScreenPhase.postPrayerDhikr) {
      return PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Container(
            margin: const EdgeInsets.all(16),
            child: PostPrayerAdhkar(status: status, now: now),
          ),
        ),
      );
    }
    final countdown = status.phase == PrayerScreenPhase.adhanCountdown ||
        status.phase == PrayerScreenPhase.iqamaCountdown;
    final showPhone = status.phase == PrayerScreenPhase.iqamaCountdown ||
        (status.phase == PrayerScreenPhase.adhanCountdown &&
            status.prayerId == 'dhuhr' &&
            status.endsAt.weekday == DateTime.friday);
    if (countdown || status.phase == PrayerScreenPhase.adhanAnnouncement) {
      final microseconds = status.remainingAt(now).inMicroseconds;
      final seconds = (microseconds / Duration.microsecondsPerSecond).ceil();
      return PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: const Color(0xFFFFF5DF),
          body: SafeArea(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          status.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _activityInk,
                            fontWeight: FontWeight.w700,
                            fontSize:
                                (constraints.maxHeight * (countdown ? .1 : .17))
                                    .clamp(22.0, 76.0)
                                    .toDouble(),
                          ),
                        ),
                      ),
                      if (countdown) ...[
                        const SizedBox(height: 12),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ExcludeSemantics(
                              child: Text(
                                '$seconds',
                                textDirection: TextDirection.ltr,
                                style: TextStyle(
                                  color: _activityInk,
                                  fontWeight: FontWeight.w800,
                                  fontSize: (constraints.maxHeight *
                                          (showPhone ? .32 : .55))
                                      .clamp(72.0, 280.0)
                                      .toDouble(),
                                  height: 1.1,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (showPhone) ...[
                        Text('يرجى إغلاق الهاتف',
                            style: TextStyle(
                                color: _phoneReminder,
                                fontSize: constraints.maxHeight * .08)),
                        Image.asset('assets/images/no-phone.png',
                            height: constraints.maxHeight * .2,
                            width: constraints.maxHeight * .2),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final black = _isBlack;
    final background = black ? Colors.black : _activityBeige;
    final remaining = status.remainingAt(now);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final iconSize =
                  (constraints.maxHeight * 0.18).clamp(56.0, 150.0).toDouble();
              final titleSize =
                  (constraints.maxHeight * 0.085).clamp(30.0, 72.0).toDouble();
              return Stack(
                fit: StackFit.expand,
                children: [
                  if (black)
                    Positioned(
                      top: 18,
                      left: 12,
                      right: 12,
                      child: Text(
                        _format12HourClock(now),
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: _phoneReminder,
                          fontSize: (constraints.maxHeight * 0.055)
                              .clamp(22.0, 44.0)
                              .toDouble(),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isAdhanAnnouncement)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Text(
                              status.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _activityInk,
                                fontSize: titleSize,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        if (black) ...[
                          Text(
                            status.phase == PrayerScreenPhase.fridayBlackout
                                ? 'استمع للخطبة بارك الله فيك'
                                : 'يرجى إغلاق الهاتف',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _phoneReminder,
                              fontSize: status.phase ==
                                      PrayerScreenPhase.fridayBlackout
                                  ? (constraints.maxHeight * .12)
                                      .clamp(36.0, 88.0)
                                      .toDouble()
                                  : titleSize,
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        if (black)
                          Semantics(
                            label: 'تذكير بإغلاق الهاتف',
                            child: black
                                ? Image.asset(
                                    'assets/images/no-phone.png',
                                    width: iconSize,
                                    height: iconSize,
                                    fit: BoxFit.contain,
                                  )
                                : Icon(
                                    Icons.phonelink_off,
                                    size: iconSize,
                                    color: _phoneReminder,
                                  ),
                          ),
                      ],
                    ),
                  ),
                  if (status.phase == PrayerScreenPhase.postPrayerDhikr)
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Text(
                        'العودة إلى الواجهة الرئيسية بعد ${_formatRemaining(remaining)}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _activityInk,
                          fontSize: 16,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _IqamaNoticeScreen extends StatefulWidget {
  const _IqamaNoticeScreen({required this.status, required this.now});

  final PrayerScreenStatus status;
  final DateTime now;

  @override
  State<_IqamaNoticeScreen> createState() => _IqamaNoticeScreenState();
}

class _IqamaNoticeScreenState extends State<_IqamaNoticeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  TextStyle _textStyle({
    required double size,
    required Color color,
    FontWeight weight = FontWeight.w400,
    double height = 1.2,
  }) =>
      TextStyle(
        fontFamily: 'Amiri',
        fontSize: size,
        height: height,
        color: color,
        fontWeight: weight,
      );

  Widget _fitLine(String value, TextStyle style) => FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          style: style,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final microseconds = widget.status.remainingAt(widget.now).inMicroseconds;
    final seconds = (microseconds / Duration.microsecondsPerSecond).ceil();
    const ink = Color(0xFF173E2B);
    const red = Color(0xFFA5222A);
    const gold = Color(0xFF866B2F);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = math
                .min(constraints.maxWidth / 1024, constraints.maxHeight / 465)
                .clamp(.7, 1.4)
                .toDouble();
            return Stack(
              children: [
                Positioned(
                  top: 10 * scale,
                  right: 14 * scale,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14 * scale,
                      vertical: 4 * scale,
                    ),
                    decoration: BoxDecoration(
                      color: ink,
                      border: Border.all(color: gold, width: scale),
                      borderRadius: BorderRadius.circular(13 * scale),
                    ),
                    child: Semantics(
                      liveRegion: true,
                      label: 'الوقت المتبقي $seconds ثانية',
                      child: Text(
                        '00:${seconds.toString().padLeft(2, '0')}',
                        textDirection: TextDirection.ltr,
                        style: _textStyle(
                          size: 24 * scale,
                          color: Colors.white,
                          weight: FontWeight.w700,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      18 * scale,
                      48 * scale,
                      18 * scale,
                      5 * scale,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _fitLine(
                          'عن أبي قتادة الحارث بن رِبعي رضي الله عنه، عن النبي ﷺ أنه قال:',
                          _textStyle(
                            size: 34 * scale,
                            color: ink,
                            weight: FontWeight.w700,
                            height: 1.28,
                          ),
                        ),
                        _fitLine(
                          '«لا تقوموا حتى تروني، وعليكم السَّكينة»',
                          _textStyle(
                            size: 49 * scale,
                            color: red,
                            weight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        _fitLine(
                          'رواه البخاري (909)',
                          _textStyle(
                            size: 23 * scale,
                            color: gold,
                            height: 1.2,
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _glow,
                          builder: (context, _) {
                            final pulse = _glow.value;
                            return Transform.scale(
                              scale: 1 + .02 * pulse,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'أيها المصلون الكرام',
                                  maxLines: 1,
                                  softWrap: false,
                                  textAlign: TextAlign.center,
                                  textDirection: TextDirection.rtl,
                                  style: _textStyle(
                                    size: 70 * scale,
                                    color: const Color(0xFF111111),
                                    weight: FontWeight.w700,
                                    height: 1.12,
                                  ).copyWith(
                                    shadows: [
                                      Shadow(
                                        color: Color.fromRGBO(
                                          195,
                                          0,
                                          32,
                                          .42 + .4 * pulse,
                                        ),
                                        blurRadius: 6 + 22 * pulse,
                                      ),
                                      Shadow(
                                        color: Color.fromRGBO(
                                          220,
                                          0,
                                          38,
                                          .22 + .38 * pulse,
                                        ),
                                        blurRadius: 13 + 28 * pulse,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        _fitLine(
                          'الإمام هو من يحدد موعد إقامة الصلاة.',
                          _textStyle(
                            size: 36 * scale,
                            color: ink,
                            weight: FontWeight.w700,
                            height: 1.24,
                          ),
                        ),
                        _fitLine(
                          'لا تقوموا حتى تروا الإمام يتقدم إلى المحراب.',
                          _textStyle(
                            size: 33 * scale,
                            color: ink,
                            height: 1.24,
                          ),
                        ),
                        _fitLine(
                          'العدّاد وُضع لتنظيم الوقت فقط.',
                          _textStyle(
                            size: 29 * scale,
                            color: gold,
                            weight: FontWeight.w700,
                            height: 1.24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BlackPrayerScreen extends StatelessWidget {
  const _BlackPrayerScreen({required this.title, required this.now});

  final String title;
  final DateTime now;

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final height = constraints.maxHeight;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: double.infinity,
                          height: (height * .14).clamp(36.0, 72.0),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _format12HourClock(now),
                              textDirection: TextDirection.ltr,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: (height * .065).clamp(30.0, 46.0),
                                fontWeight: FontWeight.w400,
                                fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.center,
                        child: SizedBox(
                          width: double.infinity,
                          height: (height * .25).clamp(64.0, 120.0),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: (height * .1).clamp(42.0, 60.0),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: SizedBox(
                          width: (height * .22).clamp(64.0, 112.0),
                          height: (height * .22).clamp(64.0, 112.0),
                          child: Image.asset(
                            'assets/images/no-phone.png',
                            key: const ValueKey('prayer-no-phone'),
                            fit: BoxFit.contain,
                            semanticLabel: 'إغلاق الهاتف',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
}

String _format12HourClock(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final second = value.second.toString().padLeft(2, '0');
  return '$hour:$minute:$second';
}

String _formatRemaining(Duration value) {
  final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '${value.inHours.toString().padLeft(2, '0')}:$minutes:$seconds';
}
