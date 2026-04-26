import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OneUIHealthWidget extends StatefulWidget {
  const OneUIHealthWidget({super.key});
  @override
  State<OneUIHealthWidget> createState() => _State();
}

class _State extends State<OneUIHealthWidget>
    with SingleTickerProviderStateMixin {
  int _steps = 6840;
  int _calories = 312;
  int _heartRate = 74;
  Timer? _sim;
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    _sim = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {
          _steps = min(_steps + Random().nextInt(12), 10000);
          _calories = min(_calories + Random().nextInt(3), 800);
          _heartRate = 68 + Random().nextInt(20);
        });
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _sim?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 20, offset: const Offset(0, 6),
        )],
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Samsung Health', style: GoogleFonts.nunito(
              color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w700)),
          const Spacer(),
          // Heart pulse dot
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, _) => Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFEF5350)
                    .withValues(alpha: 0.5 + _pulse.value * 0.5),
                boxShadow: [BoxShadow(
                  color: const Color(0xFFEF5350)
                      .withValues(alpha: _pulse.value * 0.5),
                  blurRadius: 6,
                )],
              ),
            ),
          ),
        ]),
        const SizedBox(height: 20),
        Row(children: [
          // Three arc rings
          SizedBox(
            width: 130, height: 130,
            child: Stack(children: [
              // Steps ring (outer)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _steps / 10000),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => CustomPaint(
                  size: const Size(130, 130),
                  painter: _ArcRingPainter(
                    fill: v,
                    radius: 60,
                    strokeWidth: 11,
                    gradient: [const Color(0xFFFF7043), const Color(0xFFFFA726)],
                  ),
                ),
              ),
              // Calories ring (middle)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _calories / 800),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => CustomPaint(
                      painter: _ArcRingPainter(
                        fill: v,
                        radius: 45,
                        strokeWidth: 11,
                        gradient: [const Color(0xFF66BB6A), const Color(0xFF26C6DA)],
                      ),
                    ),
                  ),
                ),
              ),
              // Heart rate ring (inner)
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) => CustomPaint(
                      painter: _ArcRingPainter(
                        fill: (_heartRate / 120).clamp(0.0, 1.0),
                        radius: 30,
                        strokeWidth: 11,
                        gradient: [const Color(0xFFEF5350), const Color(0xFFEC407A)],
                        glowAlpha: _pulse.value * 0.4,
                      ),
                    ),
                  ),
                ),
              ),
              // Center icon
              const Center(
                child: Icon(Icons.favorite_rounded,
                    color: Color(0xFFEF5350), size: 22),
              ),
            ]),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _stat('Steps', _fmt(_steps), '/ 10K',
                    const Color(0xFFFF7043)),
                const SizedBox(height: 14),
                _stat('Calories', '$_calories', ' kcal',
                    const Color(0xFF66BB6A)),
                const SizedBox(height: 14),
                _stat('Heart Rate', '$_heartRate', ' bpm',
                    const Color(0xFFEF5350)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 18),
        Container(height: 1,
            color: Colors.white.withValues(alpha: 0.06)),
        const SizedBox(height: 14),
        // Activity bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _mini(Icons.directions_walk_rounded, '${(_steps / 100).round()} min', 'Active'),
            _mini(Icons.bedtime_rounded, '7h 20m', 'Sleep'),
            _mini(Icons.local_fire_department_rounded, '$_calories cal', 'Burn'),
            _mini(Icons.water_drop_rounded, '6 / 8', 'Hydration'),
          ],
        ),
      ]),
    );
  }

  Widget _stat(String label, String value, String unit, Color color) {
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Container(
        width: 4, height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          color: color,
        ),
      ),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: GoogleFonts.nunito(
            color: Colors.white38, fontSize: 10)),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(value, style: GoogleFonts.nunito(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800,
              height: 1)),
          Text(unit, style: GoogleFonts.nunito(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ]),
    ]);
  }

  Widget _mini(IconData icon, String value, String label) => Column(children: [
    Icon(icon, color: Colors.white38, size: 16),
    const SizedBox(height: 4),
    Text(value, style: GoogleFonts.nunito(
        color: Colors.white60, fontSize: 10, fontWeight: FontWeight.w700)),
    Text(label, style: GoogleFonts.nunito(
        color: Colors.white24, fontSize: 9)),
  ]);

  String _fmt(int n) => n >= 1000
      ? '${(n / 1000).toStringAsFixed(1)}k'
      : '$n';
}

class _ArcRingPainter extends CustomPainter {
  final double fill;
  final double radius;
  final double strokeWidth;
  final List<Color> gradient;
  final double glowAlpha;

  const _ArcRingPainter({
    required this.fill,
    required this.radius,
    required this.strokeWidth,
    required this.gradient,
    this.glowAlpha = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: radius);
    const start = -pi / 2;

    // Track
    canvas.drawArc(rect, start, 2 * pi, false,
        Paint()
          ..color = gradient.first.withValues(alpha: 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth);

    if (fill <= 0) return;

    // Glow
    if (glowAlpha > 0) {
      canvas.drawArc(rect, start, 2 * pi * fill, false,
          Paint()
            ..color = gradient.first.withValues(alpha: glowAlpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth + 6
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    }

    // Gradient sweep
    final sweepGradient = SweepGradient(
      startAngle: start,
      endAngle: start + 2 * pi,
      colors: [...gradient, gradient.first],
      tileMode: TileMode.clamp,
    );
    canvas.drawArc(rect, start, 2 * pi * fill, false,
        Paint()
          ..shader = sweepGradient.createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_ArcRingPainter o) =>
      o.fill != fill || o.glowAlpha != glowAlpha;
}
