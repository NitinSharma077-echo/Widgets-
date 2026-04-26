import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../app_colors.dart';

class AnalogClockWidget extends StatefulWidget {
  final bool whiteCard;
  const AnalogClockWidget({super.key, this.whiteCard = false});

  @override
  State<AnalogClockWidget> createState() => _AnalogClockWidgetState();
}

class _AnalogClockWidgetState extends State<AnalogClockWidget> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.whiteCard ? C.cardWhite : C.cardDark;
    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: widget.whiteCard ? C.borderLight : C.border,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: CustomPaint(
          painter: _AnalogPainter(
            time: _now,
            faceColor: widget.whiteCard ? C.cardWhite : C.cardDark,
            handColor: widget.whiteCard ? C.black : C.white,
            secondColor: C.red,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _AnalogPainter extends CustomPainter {
  final DateTime time;
  final Color faceColor;
  final Color handColor;
  final Color secondColor;

  const _AnalogPainter({
    required this.time,
    required this.faceColor,
    required this.handColor,
    required this.secondColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = min(size.width, size.height) / 2;

    // Outer ring
    canvas.drawCircle(
      c, r,
      Paint()
        ..color = faceColor
        ..style = PaintingStyle.fill,
    );

    // Hour markers
    for (int i = 0; i < 60; i++) {
      final angle = i * 6 * pi / 180;
      final isMajor = i % 5 == 0;
      final outer = r * 0.92;
      final inner = isMajor ? r * 0.78 : r * 0.87;
      canvas.drawLine(
        Offset(c.dx + outer * sin(angle), c.dy - outer * cos(angle)),
        Offset(c.dx + inner * sin(angle), c.dy - inner * cos(angle)),
        Paint()
          ..color = handColor.withValues(alpha: isMajor ? 0.9 : 0.25)
          ..strokeWidth = isMajor ? r * 0.025 : r * 0.012
          ..strokeCap = StrokeCap.round,
      );
    }

    // Hour hand
    _hand(canvas, c, r * 0.52,
        ((time.hour % 12) * 30 + time.minute * 0.5) * pi / 180,
        r * 0.055, handColor);

    // Minute hand
    _hand(canvas, c, r * 0.72,
        (time.minute * 6 + time.second * 0.1) * pi / 180,
        r * 0.035, handColor);

    // Second hand
    _hand(canvas, c, r * 0.82, time.second * 6 * pi / 180,
        r * 0.018, secondColor);
    // Second tail
    _hand(canvas, c, -r * 0.2, time.second * 6 * pi / 180,
        r * 0.018, secondColor);

    // Center dots
    canvas.drawCircle(c, r * 0.06,
        Paint()..color = secondColor..style = PaintingStyle.fill);
    canvas.drawCircle(c, r * 0.03,
        Paint()..color = faceColor..style = PaintingStyle.fill);
  }

  void _hand(Canvas canvas, Offset c, double len, double angle,
      double width, Color color) {
    canvas.drawLine(
      c,
      Offset(c.dx + len * sin(angle), c.dy - len * cos(angle)),
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_AnalogPainter old) => old.time.second != time.second;
}
