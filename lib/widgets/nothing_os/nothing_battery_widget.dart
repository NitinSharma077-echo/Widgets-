import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_colors.dart';
import 'nothing_dot_utils.dart';

class NothingBatteryWidget extends StatefulWidget {
  const NothingBatteryWidget({super.key});
  @override
  State<NothingBatteryWidget> createState() => _State();
}

class _State extends State<NothingBatteryWidget>
    with SingleTickerProviderStateMixin {
  final _battery = Battery();
  int _level = 0;
  BatteryState _state = BatteryState.unknown;
  StreamSubscription<BatteryState>? _sub;
  late AnimationController _chargePulse;

  @override
  void initState() {
    super.initState();
    _chargePulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _refresh();
    _sub = _battery.onBatteryStateChanged.listen((_) => _refresh());
  }

  Future<void> _refresh() async {
    final lv = await _battery.batteryLevel;
    final st = await _battery.batteryState;
    if (mounted) setState(() { _level = lv; _state = st; });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _chargePulse.dispose();
    super.dispose();
  }

  bool get _charging => _state == BatteryState.charging;
  Color get _dotColor => _level >= 60
      ? C.white
      : _level >= 25
          ? Colors.amber
          : C.red;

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
            nDot('BATTERY', r: 2.5, gap: 1.5, color: C.textDim, dim: 0),
            const Spacer(),
            if (_charging)
              AnimatedBuilder(
                animation: _chargePulse,
                builder: (_, _) => nDot('+',
                    r: 2.5, gap: 1.5,
                    color: C.red.withValues(alpha: 0.6 + _chargePulse.value * 0.4)),
              ),
          ]),
          const SizedBox(height: 16),
          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            // Dot-grid battery shape
            SizedBox(
              width: 52, height: 90,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _level / 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, _) => CustomPaint(
                  painter: _BatteryDotPainter(
                      fill: v, color: _dotColor, charging: _charging),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              nDot('$_level', r: 7, gap: 2, color: _dotColor),
              const SizedBox(height: 4),
              nDot('%', r: 3.5, gap: 1.5,
                  color: _dotColor.withValues(alpha: 0.5), dim: 0),
              const SizedBox(height: 10),
              Text(
                _charging
                    ? 'CHARGING'
                    : _state == BatteryState.full
                        ? 'FULL'
                        : 'DISCHARGING',
                style: GoogleFonts.spaceMono(
                    color: _charging ? C.red : C.textDim,
                    fontSize: 10, letterSpacing: 1.5),
              ),
            ]),
          ]),
        ],
      ),
    );
  }
}

class _BatteryDotPainter extends CustomPainter {
  final double fill;
  final Color color;
  final bool charging;
  const _BatteryDotPainter(
      {required this.fill, required this.color, required this.charging});

  @override
  void paint(Canvas canvas, Size size) {
    const cols = 4;
    const rows = 10;
    final dotR = size.width / (cols * 2 + cols - 1) * 0.9;
    final gapX = (size.width - cols * dotR * 2) / (cols - 1);
    final bodyH = size.height - (dotR * 2 + 4);
    final gapY = (bodyH - rows * dotR * 2) / (rows - 1);

    // Terminal nub (top center)
    final termW = dotR * 4 + gapX;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH((size.width - termW) / 2, 0, termW, dotR * 2),
        const Radius.circular(3),
      ),
      Paint()..color = color.withValues(alpha: 0.3),
    );

    final bodyTop = dotR * 2 + 4.0;
    final filledRows = (fill * rows).round();

    for (int row = 0; row < rows; row++) {
      for (int col = 0; col < cols; col++) {
        final isBody = row == 0 || row == rows - 1 || col == 0 || col == cols - 1;
        final bodyRow = rows - 1 - row; // 0 = bottom
        final lit = bodyRow < filledRows || isBody;

        double alpha;
        if (isBody) {
          alpha = lit ? 0.55 : 0.12;
        } else {
          alpha = lit ? 0.85 : 0.06;
        }

        canvas.drawCircle(
          Offset(
            col * (dotR * 2 + gapX) + dotR,
            bodyTop + row * (dotR * 2 + gapY) + dotR,
          ),
          dotR,
          Paint()..color = color.withValues(alpha: alpha),
        );
      }
    }

    // Charging bolt outline
    if (charging) {
      final boltPaint = Paint()
        ..color = color.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round;
      final cx = size.width / 2;
      final midY = bodyTop + bodyH / 2;
      final path = Path()
        ..moveTo(cx + 4, midY - 10)
        ..lineTo(cx - 2, midY)
        ..lineTo(cx + 3, midY)
        ..lineTo(cx - 4, midY + 10)
        ..lineTo(cx + 2, midY)
        ..lineTo(cx - 3, midY)
        ..close();
      canvas.drawPath(path, boltPaint);
    }
  }

  @override
  bool shouldRepaint(_BatteryDotPainter o) =>
      o.fill != fill || o.charging != charging;
}
