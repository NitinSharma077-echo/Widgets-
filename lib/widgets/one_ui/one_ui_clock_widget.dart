import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ── Gradient digital clock ────────────────────────────────────────────────────
class OneUIClockWidget extends StatefulWidget {
  const OneUIClockWidget({super.key});
  @override
  State<OneUIClockWidget> createState() => _ClockState();
}

class _ClockState extends State<OneUIClockWidget> {
  late DateTime _now;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _t = Timer.periodic(const Duration(seconds: 1),
        (_) { if (mounted) setState(() => _now = DateTime.now()); });
  }

  @override
  void dispose() { _t?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('hh:mm').format(_now);
    final ampm = DateFormat('a').format(_now);
    final date = DateFormat('EEEE, MMM d').format(_now);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1E88E5), Color(0xFF42A5F5)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        boxShadow: [BoxShadow(
          color: const Color(0xFF1565C0).withValues(alpha: 0.4),
          blurRadius: 20, offset: const Offset(0, 8),
        )],
      ),
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.15), end: Offset.zero)
                        .animate(anim),
                    child: child,
                  ),
                ),
                child: Text(
                  time,
                  key: ValueKey(time),
                  style: GoogleFonts.nunito(
                    color: Colors.white,
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    letterSpacing: -1,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6, left: 6),
                child: Text(ampm,
                    style: GoogleFonts.nunito(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 18, fontWeight: FontWeight.w600)),
              ),
            ]),
            const SizedBox(height: 6),
            Text(date,
                style: GoogleFonts.nunito(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 14, fontWeight: FontWeight.w600)),
          ]),
        ),
        _AnalogMini(_now),
      ]),
    );
  }
}

class _AnalogMini extends StatelessWidget {
  final DateTime now;
  const _AnalogMini(this.now);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64, height: 64,
      child: CustomPaint(painter: _AnalogPainter(now)),
    );
  }
}

class _AnalogPainter extends CustomPainter {
  final DateTime t;
  const _AnalogPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(cx, cy);

    // Face
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()..color = Colors.white.withValues(alpha: 0.15));
    canvas.drawCircle(Offset(cx, cy), r,
        Paint()..color = Colors.white.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke..strokeWidth = 1.5);

    // Hour ticks
    for (int i = 0; i < 12; i++) {
      final a = i * 2 * pi / 12 - pi / 2;
      final inner = i % 3 == 0 ? r - 8 : r - 5;
      canvas.drawLine(
        Offset(cx + cos(a) * inner, cy + sin(a) * inner),
        Offset(cx + cos(a) * (r - 2), cy + sin(a) * (r - 2)),
        Paint()..color = Colors.white.withValues(alpha: i % 3 == 0 ? 0.7 : 0.35)
          ..strokeWidth = i % 3 == 0 ? 2 : 1,
      );
    }

    void hand(double angle, double length, double width, Color color) {
      canvas.drawLine(
        Offset(cx, cy),
        Offset(cx + cos(angle - pi / 2) * length,
               cy + sin(angle - pi / 2) * length),
        Paint()..color = color..strokeWidth = width..strokeCap = StrokeCap.round,
      );
    }

    final h = (t.hour % 12 + t.minute / 60) * 2 * pi / 12;
    final m = t.minute * 2 * pi / 60;
    final s = t.second * 2 * pi / 60;

    hand(h, r * 0.55, 2.5, Colors.white);
    hand(m, r * 0.78, 1.8, Colors.white.withValues(alpha: 0.9));
    hand(s, r * 0.82, 1.0, Colors.redAccent);

    canvas.drawCircle(Offset(cx, cy), 3,
        Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_AnalogPainter o) => o.t.second != t.second;
}

// ── Dual time-zone clock ──────────────────────────────────────────────────────
class OneUIDualClockWidget extends StatefulWidget {
  const OneUIDualClockWidget({super.key});
  @override
  State<OneUIDualClockWidget> createState() => _DualState();
}

class _DualState extends State<OneUIDualClockWidget> {
  late DateTime _now;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _t = Timer.periodic(const Duration(seconds: 1),
        (_) { if (mounted) setState(() => _now = DateTime.now()); });
  }

  @override
  void dispose() { _t?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    // Simulate second timezone (UTC+0 = local - offset)
    final localOffset = _now.timeZoneOffset;
    final utcTime = _now.toUtc();
    final nyTime = utcTime.add(const Duration(hours: -4)); // EDT

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(children: [
        Expanded(child: _zone(
          _now,
          'LOCAL',
          localOffset.inHours >= 0
              ? 'UTC+${localOffset.inHours}'
              : 'UTC${localOffset.inHours}',
          const Color(0xFF42A5F5),
        )),
        Container(width: 1, height: 60,
            color: Colors.white.withValues(alpha: 0.1)),
        Expanded(child: _zone(nyTime, 'NEW YORK', 'EDT', const Color(0xFFEF9A9A))),
      ]),
    );
  }

  Widget _zone(DateTime t, String label, String tz, Color accent) {
    final time = DateFormat('hh:mm').format(t);
    final ampm = DateFormat('a').format(t);
    return Column(children: [
      Text(label, style: GoogleFonts.nunito(
          color: Colors.white.withValues(alpha: 0.45),
          fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 2)),
      const SizedBox(height: 6),
      Row(mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(time, style: GoogleFonts.nunito(
            color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800,
            letterSpacing: -0.5, height: 1)),
        Padding(
          padding: const EdgeInsets.only(bottom: 3, left: 4),
          child: Text(ampm, style: GoogleFonts.nunito(
              color: accent, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
      ]),
      const SizedBox(height: 4),
      Text(tz, style: GoogleFonts.nunito(
          color: accent.withValues(alpha: 0.7),
          fontSize: 10, fontWeight: FontWeight.w600)),
    ]);
  }
}
