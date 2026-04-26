import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_colors.dart';
import 'nothing_dot_utils.dart';

class NothingScreenTimeWidget extends StatefulWidget {
  const NothingScreenTimeWidget({super.key});
  @override
  State<NothingScreenTimeWidget> createState() => _State();
}

class _State extends State<NothingScreenTimeWidget>
    with SingleTickerProviderStateMixin {
  int _usedMin = 285; // 4h 45m out of 6h limit
  final int _limitMin = 360;
  Timer? _timer;
  late AnimationController _blink;

  @override
  void initState() {
    super.initState();
    _blink = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 10),
        (_) { if (mounted) setState(() => _usedMin = (_usedMin + 1).clamp(0, 480)); });
  }

  @override
  void dispose() {
    _blink.dispose();
    _timer?.cancel();
    super.dispose();
  }

  double get _pct => (_usedMin / _limitMin).clamp(0.0, 1.5);
  bool get _over => _usedMin > _limitMin;

  _Mood get _mood => _pct < 0.5
      ? _Mood.happy
      : _pct < 0.85 ? _Mood.neutral : _Mood.sad;

  String get _timeStr {
    final h = _usedMin ~/ 60;
    final m = _usedMin % 60;
    return '${h}H ${m.toString().padLeft(2, '0')}M';
  }

  @override
  Widget build(BuildContext context) {
    final faceColor = _over ? Color.lerp(C.white, C.red, 0.7)! : C.white;

    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
            color: _over ? C.red.withValues(alpha: 0.4) : C.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            nDot('SCREEN TIME', r: 2, gap: 1.5, color: C.textDim, dim: 0),
            const Spacer(),
            if (_over)
              AnimatedBuilder(
                animation: _blink,
                builder: (_, _) => Container(
                  width: 6, height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: C.red.withValues(alpha: _blink.value),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            SizedBox(
              width: 72, height: 100,
              child: AnimatedBuilder(
                animation: _blink,
                builder: (_, _) => CustomPaint(
                  painter: _PhoneFacePainter(
                    mood: _mood,
                    faceColor: faceColor,
                    glowAlpha: _over ? 0.5 + _blink.value * 0.5 : 1.0,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    nDot(_timeStr, r: 5, gap: 2, color: faceColor),
                    const SizedBox(height: 8),
                    Text('DAILY USAGE',
                        style: GoogleFonts.spaceMono(
                            color: C.textDim, fontSize: 10, letterSpacing: 1.5)),
                    const SizedBox(height: 10),
                    _bar(_pct.clamp(0.0, 1.0)),
                    const SizedBox(height: 6),
                    Text(
                      _over
                          ? '+${_usedMin - _limitMin}m over limit'
                          : 'Limit: ${_limitMin ~/ 60}h ${_limitMin % 60}m',
                      style: GoogleFonts.spaceMono(
                          color: _over ? C.red : C.textDimmer, fontSize: 10),
                    ),
                  ]),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _bar(double v) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: v),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeOutCubic,
        builder: (_, val, _) => LinearProgressIndicator(
          value: val,
          minHeight: 5,
          backgroundColor: C.white.withValues(alpha: 0.07),
          valueColor: AlwaysStoppedAnimation(
              _over ? C.red : C.white.withValues(alpha: 0.75)),
        ),
      ),
    );
  }
}

enum _Mood { happy, neutral, sad }

class _PhoneFacePainter extends CustomPainter {
  final _Mood mood;
  final Color faceColor;
  final double glowAlpha;
  const _PhoneFacePainter(
      {required this.mood, required this.faceColor, required this.glowAlpha});

  void _dot(Canvas c, double x, double y, double r, Color col) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = col);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final col = faceColor.withValues(alpha: glowAlpha);

    // Phone body outline
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(4, 0, w - 8, h), const Radius.circular(10)),
      Paint()
        ..color = col.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Camera notch
    _dot(canvas, w / 2, 7, 2.5, col.withValues(alpha: 0.4));

    final fx = w / 2;
    final fy = h * 0.45;
    final eyeOffset = w * 0.22;

    // Eyes
    _dot(canvas, fx - eyeOffset, fy - 10, 3.5, col);
    _dot(canvas, fx + eyeOffset, fy - 10, 3.5, col);

    // Mouth
    switch (mood) {
      case _Mood.happy:
        for (int i = 0; i < 5; i++) {
          final t = (i / 4 - 0.5) * pi * 0.75;
          _dot(canvas, fx + sin(t) * 14, fy + 6 + cos(t) * 8, 2.5, col);
        }
      case _Mood.neutral:
        for (int i = 0; i < 5; i++) {
          _dot(canvas, fx - 10 + i * 5.0, fy + 10, 2.5, col);
        }
      case _Mood.sad:
        for (int i = 0; i < 5; i++) {
          final t = (i / 4 - 0.5) * pi * 0.75;
          _dot(canvas, fx + sin(t) * 14, fy + 18 - cos(t) * 8, 2.5, col);
        }
    }

    // Home bar
    canvas.drawLine(
      Offset(w * 0.3, h - 8),
      Offset(w * 0.7, h - 8),
      Paint()
        ..color = col.withValues(alpha: 0.25)
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_PhoneFacePainter o) =>
      o.mood != mood || o.glowAlpha != glowAlpha;
}
