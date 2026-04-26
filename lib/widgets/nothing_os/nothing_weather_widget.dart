import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_colors.dart';
import 'nothing_dot_utils.dart';

enum _W { sunny, partCloud, rainy, stormy }

class NothingWeatherWidget extends StatefulWidget {
  const NothingWeatherWidget({super.key});

  @override
  State<NothingWeatherWidget> createState() => _State();
}

class _State extends State<NothingWeatherWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  static const _forecast = [
    ('SUN', _W.sunny, 28, 18),
    ('MON', _W.partCloud, 24, 16),
    ('TUE', _W.rainy, 20, 14),
    ('WED', _W.stormy, 17, 12),
    ('THU', _W.sunny, 25, 17),
  ];

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            nDot('WEATHER', r: 2.5, gap: 1.5, color: C.textDim, dim: 0),
            const Spacer(),
            nDot('PALANPUR', r: 2, gap: 1.5, color: C.textDimmer, dim: 0),
          ]),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            SizedBox(
              width: 76, height: 76,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, _) => CustomPaint(
                  painter: _WeatherIconPainter(
                    weather: _W.sunny,
                    glow: 0.65 + _pulse.value * 0.35,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              nDot('24', r: 8, gap: 2, color: C.white),
              const SizedBox(height: 8),
              Text('Sunny', style: GoogleFonts.spaceMono(
                  color: C.textDim, fontSize: 13)),
              const SizedBox(height: 3),
              Text('H: 28°  L: 18°', style: GoogleFonts.spaceMono(
                  color: C.textDimmer, fontSize: 11)),
            ]),
          ]),
          const SizedBox(height: 14),
          Container(height: 1, color: C.white.withValues(alpha: 0.06)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _forecast.map((f) {
              final (day, w, hi, lo) = f;
              return Column(children: [
                Text(day, style: GoogleFonts.spaceMono(
                    color: C.textDim, fontSize: 9)),
                const SizedBox(height: 6),
                SizedBox(
                  width: 22, height: 22,
                  child: CustomPaint(
                      painter: _WeatherIconPainter(weather: w, glow: 0.8)),
                ),
                const SizedBox(height: 6),
                nDot('$hi', r: 2, gap: 1.5, color: C.white),
                const SizedBox(height: 3),
                nDot('$lo', r: 1.5, gap: 1.2, color: C.textDim, dim: 0),
              ]);
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _WeatherIconPainter extends CustomPainter {
  final _W weather;
  final double glow;
  const _WeatherIconPainter({required this.weather, this.glow = 1.0});

  void _dot(Canvas c, double x, double y, double r, Color col) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = col);

  void _sun(Canvas c, double cx, double cy, double s) {
    _dot(c, cx, cy, 10 * s, Colors.amber.withValues(alpha: glow));
    for (int i = 0; i < 8; i++) {
      final a = i * pi / 4;
      _dot(c, cx + cos(a) * 18 * s, cy + sin(a) * 18 * s, 4 * s,
          Colors.amber.withValues(alpha: glow * 0.65));
    }
    for (int i = 0; i < 8; i++) {
      final a = i * pi / 4 + pi / 8;
      _dot(c, cx + cos(a) * 26 * s, cy + sin(a) * 26 * s, 2.5 * s,
          Colors.amber.withValues(alpha: glow * 0.3));
    }
  }

  void _cloud(Canvas c, double cx, double cy, double s, {double a = 1.0}) {
    final col = Colors.white.withValues(alpha: a);
    for (final (dx, dy, r) in [
      (-16.0, 8.0, 9.0), (-5.0, 2.0, 12.0), (8.0, 0.0, 13.0),
      (20.0, 5.0, 10.0), (28.0, 10.0, 7.0), (-22.0, 12.0, 6.0),
    ]) {
      _dot(c, cx + dx * s, cy + dy * s, r * s, col);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final s = size.width / 80;
    switch (weather) {
      case _W.sunny:
        _sun(canvas, cx, cy, s);
      case _W.partCloud:
        _dot(canvas, cx - 6 * s, cy + 6 * s, 7 * s,
            Colors.amber.withValues(alpha: glow * 0.75));
        for (int i = 0; i < 6; i++) {
          final a = i * pi / 3;
          _dot(canvas, cx - 6 * s + cos(a) * 13 * s,
              cy + 6 * s + sin(a) * 13 * s, 3 * s,
              Colors.amber.withValues(alpha: glow * 0.35));
        }
        _cloud(canvas, cx + 6 * s, cy - 4 * s, s, a: glow);
      case _W.rainy:
        _cloud(canvas, cx, cy - 10 * s, s, a: glow * 0.85);
        for (final (dx, dy) in [
          (-10.0, 14.0), (-3.0, 18.0), (4.0, 14.0),
          (11.0, 18.0), (0.0, 22.0),
        ]) {
          _dot(canvas, cx + dx * s, cy + dy * s, 2.5 * s,
              Colors.blue.withValues(alpha: glow * 0.8));
        }
      case _W.stormy:
        _cloud(canvas, cx, cy - 12 * s, s, a: glow * 0.65);
        for (final (dx, dy, r) in [
          (0.0, 4.0, 3.5), (-2.0, 10.0, 3.0), (2.0, 10.0, 2.5),
          (-1.0, 16.0, 3.0), (1.5, 22.0, 2.0),
        ]) {
          _dot(canvas, cx + dx * s, cy + dy * s, r * s,
              Colors.yellowAccent.withValues(alpha: glow));
        }
    }
  }

  @override
  bool shouldRepaint(_WeatherIconPainter o) =>
      o.weather != weather || o.glow != glow;
}
