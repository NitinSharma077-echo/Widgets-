import 'package:flutter/material.dart';

const kNDot = <String, List<int>>{
  '0': [7, 5, 5, 5, 7], '1': [3, 1, 1, 1, 7],
  '2': [7, 1, 7, 4, 7], '3': [7, 1, 3, 1, 7],
  '4': [5, 5, 7, 1, 1], '5': [7, 4, 7, 1, 7],
  '6': [7, 4, 7, 5, 7], '7': [7, 1, 2, 2, 2],
  '8': [7, 5, 7, 5, 7], '9': [7, 5, 7, 1, 7],
  ':': [0, 1, 0, 1, 0], ' ': [0, 0, 0, 0, 0],
  'A': [7, 5, 7, 5, 5], 'B': [6, 5, 6, 5, 6],
  'C': [7, 4, 4, 4, 7], 'D': [6, 5, 5, 5, 6],
  'E': [7, 4, 6, 4, 7], 'F': [7, 4, 6, 4, 4],
  'G': [7, 4, 5, 5, 7], 'H': [5, 5, 7, 5, 5],
  'I': [7, 2, 2, 2, 7], 'J': [1, 1, 1, 5, 7],
  'K': [5, 5, 6, 5, 5], 'L': [4, 4, 4, 4, 7],
  'M': [5, 7, 5, 5, 5], 'N': [5, 7, 7, 5, 5],
  'O': [7, 5, 5, 5, 7], 'P': [7, 5, 7, 4, 4],
  'Q': [7, 5, 5, 7, 1], 'R': [7, 5, 6, 5, 5],
  'S': [7, 4, 7, 1, 7], 'T': [7, 2, 2, 2, 2],
  'U': [5, 5, 5, 5, 7], 'V': [5, 5, 5, 5, 2],
  'W': [5, 5, 5, 7, 5], 'X': [5, 5, 2, 5, 5],
  'Y': [5, 5, 7, 2, 2], 'Z': [7, 1, 2, 4, 7],
  '%': [5, 1, 2, 4, 5], '-': [0, 0, 7, 0, 0],
  '+': [0, 2, 7, 2, 0], '/': [1, 1, 2, 4, 4],
};

bool _isNarrow(String ch) => ch == ':';

int _cols(String ch) => _isNarrow(ch) ? 1 : 3;

Size nDotSize(String text, double r, double gap) {
  final step = r * 2 + gap;
  double w = 0;
  for (final ch in text.toUpperCase().characters) {
    w += (_cols(ch) + 1) * step;
  }
  return Size(w, 5 * step);
}

class NDotPainter extends CustomPainter {
  final String text;
  final Color on;
  final Color off;
  final double r;
  final double gap;

  const NDotPainter({
    required this.text,
    required this.on,
    required this.off,
    required this.r,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final step = r * 2 + gap;
    double x = 0;
    final onP = Paint()..color = on;
    final offP = Paint()..color = off;
    for (final ch in text.toUpperCase().characters) {
      final narrow = _isNarrow(ch);
      final pat = kNDot[ch] ?? kNDot[' ']!;
      final cols = _cols(ch);
      for (int row = 0; row < 5; row++) {
        for (int col = 0; col < cols; col++) {
          final lit = narrow
              ? pat[row] != 0
              : ((pat[row] >> (2 - col)) & 1) == 1;
          canvas.drawCircle(
            Offset(x + col * step + r, row * step + r),
            r,
            lit ? onP : offP,
          );
        }
      }
      x += (cols + 1) * step;
    }
  }

  @override
  bool shouldRepaint(NDotPainter old) => old.text != text || old.on != on;
}

/// Renders [text] as a dot-matrix display.
Widget nDot(
  String text, {
  double r = 4,
  double gap = 2,
  Color color = Colors.white,
  double dim = 0.08,
}) {
  final sz = nDotSize(text, r, gap);
  return CustomPaint(
    painter: NDotPainter(
      text: text,
      on: color,
      off: color.withValues(alpha: dim),
      r: r,
      gap: gap,
    ),
    size: sz,
  );
}
