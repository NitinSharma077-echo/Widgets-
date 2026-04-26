import 'dart:async';
import 'dart:math';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/device_service.dart';

/// Arc-style battery widget — dark card
class BatteryArcWidget extends StatefulWidget {
  const BatteryArcWidget({super.key});

  @override
  State<BatteryArcWidget> createState() => _BatteryArcState();
}

class _BatteryArcState extends State<BatteryArcWidget> {
  final _battery = Battery();
  int _level = 0;
  BatteryState _state = BatteryState.unknown;
  double? _temp;
  StreamSubscription<BatteryState>? _sub;

  @override
  void initState() {
    super.initState();
    _refresh();
    _sub = _battery.onBatteryStateChanged.listen((_) => _refresh());
  }

  Future<void> _refresh() async {
    final lv = await _battery.batteryLevel;
    final st = await _battery.batteryState;
    final tmp = await DeviceService.getBatteryTemperature();
    if (mounted) setState(() { _level = lv; _state = st; _temp = tmp; });
  }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }

  Color get _fg => _level >= 60 ? C.white : _level >= 25 ? Colors.amber : C.red;
  bool get _charging => _state == BatteryState.charging;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('BATTERY',
                style: TextStyle(color: C.textDim, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
            if (_charging) const Icon(Icons.bolt_rounded, color: C.red, size: 14),
          ]),
          const SizedBox(height: 12),
          SizedBox(
            width: 90, height: 90,
            child: CustomPaint(
              painter: _ArcPainter(_level / 100, _fg),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('$_level',
                      style: TextStyle(color: _fg, fontSize: 26,
                          fontWeight: FontWeight.w900)),
                  Text('%', style: TextStyle(color: _fg.withValues(alpha: 0.6),
                      fontSize: 11)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (_temp != null)
            Text('${_temp!.toStringAsFixed(1)}°C',
                style: const TextStyle(color: C.textDim, fontSize: 11)),
          Text(
            _charging ? 'Charging' :
              _state == BatteryState.full ? 'Full' :
              _state == BatteryState.discharging ? 'Discharging' : '',
            style: const TextStyle(color: C.textDim, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double value;
  final Color color;
  const _ArcPainter(this.value, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = min(size.width, size.height) / 2 - 6;
    final stroke = 7.0;
    final startAngle = -pi * 0.75;
    final sweep = pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      startAngle, sweep, false,
      Paint()..color = C.white.withValues(alpha: 0.07)
        ..style = PaintingStyle.stroke..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    if (value > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        startAngle, sweep * value, false,
        Paint()..color = color..style = PaintingStyle.stroke
          ..strokeWidth = stroke..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.value != value;
}

/// White-card battery — shows dual battery like AirPods widget
class BatteryDualWidget extends StatefulWidget {
  const BatteryDualWidget({super.key});

  @override
  State<BatteryDualWidget> createState() => _BatteryDualState();
}

class _BatteryDualState extends State<BatteryDualWidget> {
  final _battery = Battery();
  int _level = 0;
  BatteryState _state = BatteryState.unknown;
  StreamSubscription<BatteryState>? _sub;

  @override
  void initState() {
    super.initState();
    _refresh();
    _sub = _battery.onBatteryStateChanged.listen((_) => _refresh());
  }

  Future<void> _refresh() async {
    final lv = await _battery.batteryLevel;
    final st = await _battery.batteryState;
    if (mounted) setState(() { _level = lv; _state = st; });
  }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final charging = _state == BatteryState.charging;
    return Container(
      decoration: BoxDecoration(
        color: C.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.borderLight),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('PHONE',
                style: TextStyle(color: Colors.black54, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
            if (charging)
              const Icon(Icons.bolt_rounded, color: C.red, size: 14),
          ]),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('$_level',
                style: const TextStyle(color: C.black, fontSize: 44,
                    fontWeight: FontWeight.w900, height: 1)),
            const Text('%',
                style: TextStyle(color: Colors.black38, fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          _bar(_level / 100),
          const SizedBox(height: 6),
          Text(
            charging ? '⚡ Charging' : '$_level% remaining',
            style: const TextStyle(color: Colors.black45, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _bar(double v) {
    final color = v >= 0.6 ? const Color(0xFF2E7D32) : v >= 0.25 ? Colors.orange : C.red;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: v,
        minHeight: 6,
        backgroundColor: Colors.black.withValues(alpha: 0.08),
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}
