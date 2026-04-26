import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class OneUIWeatherWidget extends StatefulWidget {
  const OneUIWeatherWidget({super.key});
  @override
  State<OneUIWeatherWidget> createState() => _State();
}

class _State extends State<OneUIWeatherWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _sunSpin;

  static const _hourly = [
    ('NOW', 24, 'sunny'), ('1PM', 26, 'sunny'), ('2PM', 27, 'sunny'),
    ('3PM', 25, 'partly'), ('4PM', 22, 'cloudy'), ('5PM', 20, 'rainy'),
  ];

  @override
  void initState() {
    super.initState();
    _sunSpin = AnimationController(
        vsync: this, duration: const Duration(seconds: 20))..repeat();
  }

  @override
  void dispose() { _sunSpin.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('EEE, MMM d').format(DateTime.now());

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF64B5F6)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ),
        boxShadow: [BoxShadow(
          color: const Color(0xFF1565C0).withValues(alpha: 0.35),
          blurRadius: 20, offset: const Offset(0, 8),
        )],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Row(children: [
          const Icon(Icons.location_on_rounded,
              color: Colors.white70, size: 14),
          const SizedBox(width: 4),
          Text('Palanpur, IN', style: GoogleFonts.nunito(
              color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(date, style: GoogleFonts.nunito(
              color: Colors.white54, fontSize: 11)),
        ]),
        const SizedBox(height: 18),
        // Main weather row
        Row(children: [
          // Animated sun
          SizedBox(
            width: 80, height: 80,
            child: AnimatedBuilder(
              animation: _sunSpin,
              builder: (_, _) => CustomPaint(
                painter: _SunPainter(angle: _sunSpin.value * 2 * pi),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('24', style: GoogleFonts.nunito(
                  color: Colors.white, fontSize: 62,
                  fontWeight: FontWeight.w300, height: 1)),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('°C', style: GoogleFonts.nunito(
                    color: Colors.white70, fontSize: 22,
                    fontWeight: FontWeight.w400)),
              ),
            ]),
            Text('Sunny', style: GoogleFonts.nunito(
                color: Colors.white, fontSize: 18, fontWeight: FontWeight.w400)),
            Text('Feels like 26°  H:28  L:18',
                style: GoogleFonts.nunito(
                    color: Colors.white60, fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 18),
        // Extra metrics row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _metric(Icons.water_drop_outlined, '62%', 'Humidity'),
            _vdivider(),
            _metric(Icons.air_rounded, '14 km/h', 'Wind'),
            _vdivider(),
            _metric(Icons.visibility_outlined, '10 km', 'Visibility'),
          ],
        ),
        const SizedBox(height: 16),
        Container(height: 1,
            color: Colors.white.withValues(alpha: 0.15)),
        const SizedBox(height: 14),
        // Hourly forecast
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _hourly.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final (h, temp, cond) = _hourly[i];
              return _hourlyTile(h, temp, cond);
            },
          ),
        ),
      ]),
    );
  }

  Widget _metric(IconData icon, String value, String label) => Column(
    children: [
      Icon(icon, color: Colors.white70, size: 18),
      const SizedBox(height: 4),
      Text(value, style: GoogleFonts.nunito(
          color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
      Text(label, style: GoogleFonts.nunito(
          color: Colors.white60, fontSize: 10)),
    ],
  );

  Widget _vdivider() => Container(
      width: 1, height: 36,
      color: Colors.white.withValues(alpha: 0.15));

  Widget _hourlyTile(String hour, int temp, String cond) {
    final icon = cond == 'sunny'
        ? Icons.wb_sunny_rounded
        : cond == 'partly'
            ? Icons.wb_cloudy_rounded
            : cond == 'cloudy'
                ? Icons.cloud_rounded
                : Icons.grain_rounded;
    final iconColor = cond == 'sunny'
        ? Colors.amber
        : cond == 'rainy'
            ? Colors.lightBlueAccent
            : Colors.white70;
    return Container(
      width: 52,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(hour, style: GoogleFonts.nunito(
              color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w700)),
          Icon(icon, color: iconColor, size: 18),
          Text('$temp°', style: GoogleFonts.nunito(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SunPainter extends CustomPainter {
  final double angle;
  const _SunPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(cx, cy);

    // Glow
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()..color = Colors.amber.withValues(alpha: 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));

    // Rays
    for (int i = 0; i < 12; i++) {
      final a = angle + i * 2 * pi / 12;
      final short = i % 2 == 0;
      final inner = r * (short ? 0.60 : 0.55);
      final outer = r * (short ? 0.88 : 0.82);
      canvas.drawLine(
        Offset(cx + cos(a) * inner, cy + sin(a) * inner),
        Offset(cx + cos(a) * outer, cy + sin(a) * outer),
        Paint()
          ..color = Colors.amber.withValues(alpha: short ? 0.9 : 0.55)
          ..strokeWidth = short ? 2.5 : 1.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Core
    canvas.drawCircle(Offset(cx, cy), r * 0.45,
        Paint()..color = Colors.amber.withValues(alpha: 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawCircle(Offset(cx, cy), r * 0.40,
        Paint()..color = Colors.amber.shade300);
    canvas.drawCircle(Offset(cx, cy), r * 0.28,
        Paint()..color = Colors.amber.shade100);
  }

  @override
  bool shouldRepaint(_SunPainter o) => o.angle != angle;
}
