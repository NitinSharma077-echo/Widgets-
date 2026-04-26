import 'dart:async';
import 'package:flutter/material.dart';
import '../services/device_service.dart';
import 'base_widget_card.dart';

class TemperatureWidget extends StatefulWidget {
  const TemperatureWidget({super.key});

  @override
  State<TemperatureWidget> createState() => _TemperatureWidgetState();
}

class _TemperatureWidgetState extends State<TemperatureWidget> {
  double? _temp;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final temp = await DeviceService.getBatteryTemperature();
    if (mounted) setState(() => _temp = temp);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Color get _color {
    if (_temp == null) return Colors.grey;
    if (_temp! < 30) return const Color(0xFF4FC3F7);
    if (_temp! < 38) return const Color(0xFF66BB6A);
    if (_temp! < 45) return const Color(0xFFFFA726);
    return const Color(0xFFEF5350);
  }

  String get _label {
    if (_temp == null) return 'N/A';
    if (_temp! < 30) return 'Cool';
    if (_temp! < 38) return 'Normal';
    if (_temp! < 45) return 'Warm';
    return 'Hot';
  }

  double get _progress {
    if (_temp == null) return 0;
    return ((_temp! - 20) / 40).clamp(0.0, 1.0);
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
                'Temp',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              Icon(Icons.thermostat_rounded, color: _color, size: 16),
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
                  value: _progress,
                  strokeWidth: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation(_color),
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  _temp != null ? '${_temp!.toStringAsFixed(0)}°' : '--°',
                  style: TextStyle(
                    color: _color,
                    fontSize: 20,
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
              _label,
              style: TextStyle(
                color: _color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Battery temp',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.3),
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
