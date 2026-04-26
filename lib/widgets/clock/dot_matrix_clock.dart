import 'dart:async';
import 'package:flutter/material.dart';
import '../../app_colors.dart';

// 5-row × 3-col patterns (row bitmask, MSB=left)
const _kPatterns = {
  '0': [7, 5, 5, 5, 7],
  '1': [3, 1, 1, 1, 7],
  '2': [7, 1, 7, 4, 7],
  '3': [7, 1, 3, 1, 7],
  '4': [5, 5, 7, 1, 1],
  '5': [7, 4, 7, 1, 7],
  '6': [7, 4, 7, 5, 7],
  '7': [7, 1, 2, 2, 2],
  '8': [7, 5, 7, 5, 7],
  '9': [7, 5, 7, 1, 7],
  ':': [0, 1, 0, 1, 0],
  ' ': [0, 0, 0, 0, 0],
};

class DotMatrixClockWidget extends StatefulWidget {
  final bool showSeconds;
  final Color? dotColor;
  final Color? cardColor;
  const DotMatrixClockWidget({
    super.key,
    this.showSeconds = false,
    this.dotColor,
    this.cardColor,
  });

  @override
  State<DotMatrixClockWidget> createState() => _DotMatrixClockState();
}

class _DotMatrixClockState extends State<DotMatrixClockWidget> {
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
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    final s = _now.second.toString().padLeft(2, '0');
    final text = widget.showSeconds ? '$h:$m:$s' : '$h:$m';
    final dot = widget.dotColor ?? C.white;
    final card = widget.cardColor ?? C.cardDark;

    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: CustomPaint(
          painter: _DotPainter(
            text: text,
            activeColor: dot,
            inactiveColor: dot.withValues(alpha: 0.08),
            dotR: 6,
            gap: 2,
          ),
          size: _calcSize(text, 6, 2),
        ),
      ),
    );
  }

  Size _calcSize(String text, double dotR, double gap) {
    double w = 0;
    for (final ch in text.characters) {
      final cols = ch == ':' ? 1 : 3;
      w += (cols + 1) * (dotR * 2 + gap);
    }
    final h = 5 * (dotR * 2 + gap);
    return Size(w, h);
  }
}

class _DotPainter extends CustomPainter {
  final String text;
  final Color activeColor;
  final Color inactiveColor;
  final double dotR;
  final double gap;

  const _DotPainter({
    required this.text,
    required this.activeColor,
    required this.inactiveColor,
    required this.dotR,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double x = 0;
    final step = dotR * 2 + gap;
    for (final ch in text.characters) {
      final pat = _kPatterns[ch] ?? _kPatterns[' ']!;
      final cols = ch == ':' ? 1 : 3;
      for (int row = 0; row < 5; row++) {
        for (int col = 0; col < cols; col++) {
          final lit = ch == ':'
              ? pat[row] == 1
              : ((pat[row] >> (2 - col)) & 1) == 1;
          canvas.drawCircle(
            Offset(x + col * step + dotR, row * step + dotR),
            dotR,
            Paint()..color = lit ? activeColor : inactiveColor,
          );
        }
      }
      x += (cols + 1) * step;
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) => old.text != text;
}
