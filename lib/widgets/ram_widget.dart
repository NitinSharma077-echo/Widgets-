import 'dart:async';
import 'package:flutter/material.dart';
import '../services/device_service.dart';
import 'base_widget_card.dart';

class RamWidget extends StatefulWidget {
  const RamWidget({super.key});

  @override
  State<RamWidget> createState() => _RamWidgetState();
}

class _RamWidgetState extends State<RamWidget> {
  int _total = 0;
  int _available = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _refresh());
  }

  Future<void> _refresh() async {
    final info = await DeviceService.getRamInfo();
    if (info != null && mounted) {
      setState(() {
        _total = info['total']!;
        _available = info['available']!;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  int get _used => _total > _available ? _total - _available : 0;
  double get _percent => _total > 0 ? (_used / _total).clamp(0.0, 1.0) : 0;

  String _fmt(int bytes) {
    if (bytes <= 0) return '—';
    final gb = bytes / (1024 * 1024 * 1024);
    if (gb >= 1) return '${gb.toStringAsFixed(1)} GB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(0)} MB';
  }

  Color get _color {
    if (_percent < 0.7) return const Color(0xFF7E57C2);
    if (_percent < 0.85) return const Color(0xFFFFA726);
    return const Color(0xFFEF5350);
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
                'RAM',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              Icon(Icons.memory_rounded, color: _color, size: 16),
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
                  value: _percent,
                  strokeWidth: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation(_color),
                  strokeCap: StrokeCap.round,
                ),
                Text(
                  _total > 0 ? '${(_percent * 100).toStringAsFixed(0)}%' : '—',
                  style: TextStyle(
                    color: _color,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _fmt(_used),
            style: const TextStyle(
                color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
          ),
          Text(
            'of ${_fmt(_total)}',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.35), fontSize: 11),
          ),
        ],
      ),
    );
  }
}
