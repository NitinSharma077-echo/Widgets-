import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_colors.dart';
import 'nothing_dot_utils.dart';

class NothingMediaWidget extends StatefulWidget {
  const NothingMediaWidget({super.key});
  @override
  State<NothingMediaWidget> createState() => _State();
}

class _State extends State<NothingMediaWidget>
    with SingleTickerProviderStateMixin {
  bool _playing = false;
  double _progress = 0.38;
  Timer? _ticker;
  late AnimationController _spin;

  static const _tracks = [
    ('The Other Side', 'Akuvi', '3:42'),
    ('Blinding Lights', 'The Weeknd', '3:20'),
    ('Starboy', 'The Weeknd', '3:50'),
  ];
  int _idx = 0;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this,
        duration: const Duration(seconds: 10))..repeat();
    _spin.stop();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _spin.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _spin.repeat();
      _ticker = Timer.periodic(const Duration(milliseconds: 400), (_) {
        if (mounted) setState(() => _progress = (_progress + 0.003).clamp(0, 1));
      });
    } else {
      _spin.stop();
      _ticker?.cancel();
    }
  }

  void _next() => setState(() { _idx = (_idx + 1) % _tracks.length; _progress = 0; });
  void _prev() => setState(() { _idx = (_idx - 1 + _tracks.length) % _tracks.length; _progress = 0; });

  @override
  Widget build(BuildContext context) {
    final (title, artist, dur) = _tracks[_idx];
    final dotCount = 32;
    final filled = (_progress * dotCount).round();

    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(children: [
        Row(children: [
          // Vinyl dot record
          AnimatedBuilder(
            animation: _spin,
            builder: (_, _) => SizedBox(
              width: 72, height: 72,
              child: CustomPaint(
                painter: _VinylPainter(angle: _spin.value * 2 * pi),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              nDot('MEDIA', r: 2, gap: 1.5, color: C.textDim, dim: 0),
              const SizedBox(height: 8),
              Text(title,
                  style: GoogleFonts.spaceMono(color: C.white,
                      fontSize: 13, fontWeight: FontWeight.bold),
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(artist, style: GoogleFonts.spaceMono(
                  color: C.textDim, fontSize: 11)),
            ]),
          ),
          Text(dur, style: GoogleFonts.spaceMono(
              color: C.textDimmer, fontSize: 10)),
        ]),
        const SizedBox(height: 14),
        // Dot progress bar
        Row(
          children: List.generate(dotCount, (i) {
            final lit = i < filled;
            return Expanded(
              child: Container(
                height: 5,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: lit
                      ? C.white.withValues(alpha: 0.85)
                      : C.white.withValues(alpha: 0.07),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 14),
        // Controls
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _ctl(Icons.skip_previous_rounded, _prev),
          const SizedBox(width: 20),
          GestureDetector(
            onTap: _toggle,
            child: Container(
              width: 46, height: 46,
              decoration: const BoxDecoration(
                  color: C.white, shape: BoxShape.circle),
              child: Icon(
                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: C.black, size: 24),
            ),
          ),
          const SizedBox(width: 20),
          _ctl(Icons.skip_next_rounded, _next),
        ]),
      ]),
    );
  }

  Widget _ctl(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Icon(icon, color: C.textDim, size: 28),
  );
}

class _VinylPainter extends CustomPainter {
  final double angle;
  const _VinylPainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = min(cx, cy);

    // Concentric rings of dots (vinyl grooves)
    final rings = 6;
    for (int ring = 0; ring < rings; ring++) {
      final radius = maxR * (0.22 + ring * 0.13);
      final dotsInRing = (2 * pi * radius / 5.5).round().clamp(6, 48);
      final dotR = ring == 0 ? 4.5 : (1.8 - ring * 0.12).clamp(0.8, 2.0);

      for (int d = 0; d < dotsInRing; d++) {
        final a = angle + d * 2 * pi / dotsInRing;
        final alpha = ring == 0
            ? 0.9
            : 0.12 + (ring / rings) * 0.08;
        canvas.drawCircle(
          Offset(cx + cos(a) * radius, cy + sin(a) * radius),
          dotR,
          Paint()..color = C.white.withValues(alpha: alpha),
        );
      }
    }

    // Center label dot
    canvas.drawCircle(Offset(cx, cy), 6, Paint()..color = C.red);
    canvas.drawCircle(Offset(cx, cy), 2.5,
        Paint()..color = C.white.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(_VinylPainter o) => o.angle != angle;
}
