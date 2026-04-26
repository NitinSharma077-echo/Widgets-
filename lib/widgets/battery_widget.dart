import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'base_widget_card.dart';

class BatteryWidget extends StatefulWidget {
  const BatteryWidget({super.key});

  @override
  State<BatteryWidget> createState() => _BatteryWidgetState();
}

class _BatteryWidgetState extends State<BatteryWidget> {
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
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;
    if (mounted) setState(() { _level = level; _state = state; });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Color get _color {
    if (_level >= 60) return const Color(0xFF66BB6A);
    if (_level >= 25) return const Color(0xFFFFA726);
    return const Color(0xFFEF5350);
  }

  String get _stateLabel {
    switch (_state) {
      case BatteryState.charging: return 'Charging';
      case BatteryState.discharging: return 'Discharging';
      case BatteryState.full: return 'Full';
      case BatteryState.connectedNotCharging: return 'Connected';
      default: return 'Unknown';
    }
  }

  IconData get _stateIcon {
    switch (_state) {
      case BatteryState.charging: return Icons.bolt_rounded;
      case BatteryState.full: return Icons.battery_full;
      default: return Icons.battery_std;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidgetCard(
      accentColor: _color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Battery',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              Icon(_stateIcon, color: _color, size: 16),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: _level / 100,
                  strokeWidth: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation(_color),
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  '$_level%',
                  style: TextStyle(
                    color: _color,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: _color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _stateLabel,
              style: TextStyle(
                color: _color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
