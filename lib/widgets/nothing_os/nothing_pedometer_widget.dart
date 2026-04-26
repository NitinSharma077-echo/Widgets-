import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_colors.dart';
import 'nothing_dot_utils.dart';

class NothingPedometerWidget extends StatefulWidget {
  const NothingPedometerWidget({super.key});
  @override
  State<NothingPedometerWidget> createState() => _State();
}

class _State extends State<NothingPedometerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _walk;
  int _steps = 3200;
  final int _goal = 10000;
  Timer? _stepTimer;

  @override
  void initState() {
    super.initState();
    _walk = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();
    _stepTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (mounted) {
        setState(() => _steps = min(_steps + Random().nextInt(8) + 2, _goal));
      }
    });
  }

  @override
  void dispose() {
    _walk.dispose();
    _stepTimer?.cancel();
    super.dispose();
  }

  double get _pct => _steps / _goal;

  @override
  Widget build(BuildContext context) {
    final dotCount = 28;
    final filledDots = (_pct * dotCount).round();

    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          nDot('FITNESS', r: 2.5, gap: 1.5, color: C.textDim, dim: 0),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            // Walking figure
            SizedBox(
              width: 56, height: 80,
              child: AnimatedBuilder(
                animation: _walk,
                builder: (_, _) => CustomPaint(
                  painter: _FigurePainter(
                    phase: _walk.value * 2 * pi,
                    color: C.white,
                    walking: true,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              nDot(_fmt(_steps), r: 6, gap: 2, color: C.white),
              const SizedBox(height: 6),
              Text('STEPS TODAY', style: GoogleFonts.spaceMono(
                  color: C.textDim, fontSize: 10, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Row(children: [
                _stat('GOAL', _fmt(_goal)),
                const SizedBox(width: 16),
                _stat('LEFT', _fmt(_goal - _steps)),
                const SizedBox(width: 16),
                _stat('DONE', '${(_pct * 100).round()}%'),
              ]),
            ]),
          ]),
          const SizedBox(height: 14),
          // Dot progress trail
          Row(
            children: List.generate(dotCount, (i) {
              final lit = i < filledDots;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: lit
                        ? C.red.withValues(alpha: 0.85)
                        : C.white.withValues(alpha: 0.08),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: GoogleFonts.spaceMono(
          color: C.white, fontSize: 12, fontWeight: FontWeight.bold)),
      Text(label, style: GoogleFonts.spaceMono(
          color: C.textDimmer, fontSize: 9)),
    ],
  );

  String _fmt(int n) => n >= 1000
      ? '${n ~/ 1000}${(n % 1000).toString().padLeft(3, '0')}'
      : '$n';
}

class _FigurePainter extends CustomPainter {
  final double phase;
  final Color color;
  final bool walking;
  const _FigurePainter({required this.phase, required this.color, required this.walking});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final bob = walking ? sin(phase * 2) * 1.5 : 0.0;

    final headR = 7.0;
    final headY = headR + bob;
    final shoulderY = headR * 2 + 6 + bob;
    final hipY = shoulderY + 20;
    final legLen = 20.0;
    final armLen = 14.0;

    // head
    canvas.drawCircle(Offset(cx, headY), headR,
        Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2.0);

    // body
    canvas.drawLine(Offset(cx, headY + headR), Offset(cx, hipY + bob), p);

    if (walking) {
      final legSwing = sin(phase) * 0.45;
      final armSwing = sin(phase) * 0.35;

      // left leg (forward when phase in [0,π])
      canvas.drawLine(Offset(cx, hipY + bob),
          Offset(cx + sin(legSwing) * legLen, hipY + bob + cos(legSwing) * legLen), p);
      // right leg (opposite)
      canvas.drawLine(Offset(cx, hipY + bob),
          Offset(cx - sin(legSwing) * legLen, hipY + bob + cos(legSwing) * legLen), p);
      // left arm
      canvas.drawLine(Offset(cx, shoulderY),
          Offset(cx - sin(armSwing) * armLen, shoulderY + cos(armSwing) * armLen), p);
      // right arm
      canvas.drawLine(Offset(cx, shoulderY),
          Offset(cx + sin(armSwing) * armLen, shoulderY + cos(armSwing) * armLen), p);
    } else {
      canvas.drawLine(Offset(cx, shoulderY),
          Offset(cx - armLen, shoulderY + armLen * 0.4), p);
      canvas.drawLine(Offset(cx, shoulderY),
          Offset(cx + armLen, shoulderY + armLen * 0.4), p);
      canvas.drawLine(Offset(cx, hipY), Offset(cx - 8, hipY + legLen), p);
      canvas.drawLine(Offset(cx, hipY), Offset(cx + 8, hipY + legLen), p);
    }
  }

  @override
  bool shouldRepaint(_FigurePainter o) => o.phase != phase;
}
