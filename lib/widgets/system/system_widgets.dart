import 'dart:async';
import 'package:flutter/material.dart';
import '../../app_colors.dart';
import '../../services/device_service.dart';

class StorageWidget extends StatefulWidget {
  const StorageWidget({super.key});
  @override
  State<StorageWidget> createState() => _StorageState();
}

class _StorageState extends State<StorageWidget> {
  int _total = 0, _used = 0;

  @override
  void initState() { super.initState(); _refresh(); }

  Future<void> _refresh() async {
    final info = await DeviceService.getStorageInfo();
    if (info != null && mounted) {
      setState(() { _total = info['total']!; _used = info['used']!; });
    }
  }

  double get _pct => _total > 0 ? (_used / _total).clamp(0.0, 1.0) : 0;

  String _gb(int b) {
    final g = b / (1024 * 1024 * 1024);
    return g >= 1 ? '${g.toStringAsFixed(0)} GB' : '${(b / (1024 * 1024)).toStringAsFixed(0)} MB';
  }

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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [
            const Icon(Icons.storage_rounded, color: C.textDim, size: 16),
            const SizedBox(width: 6),
            const Text('STORAGE',
                style: TextStyle(color: C.textDim, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
          ]),
          const SizedBox(height: 12),
          Text(_gb(_used),
              style: const TextStyle(color: C.white, fontSize: 28,
                  fontWeight: FontWeight.w900)),
          Text('of ${_gb(_total)}',
              style: const TextStyle(color: C.textDim, fontSize: 12)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _pct,
              minHeight: 5,
              backgroundColor: C.white.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation(
                  _pct > 0.9 ? C.red : _pct > 0.7 ? Colors.amber : C.white),
            ),
          ),
          const SizedBox(height: 4),
          Text('${(_pct * 100).toStringAsFixed(0)}% used',
              style: const TextStyle(color: C.textDim, fontSize: 10)),
        ],
      ),
    );
  }
}

class RamWidget extends StatefulWidget {
  const RamWidget({super.key});
  @override
  State<RamWidget> createState() => _RamState();
}

class _RamState extends State<RamWidget> {
  int _total = 0, _avail = 0;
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
      setState(() { _total = info['total']!; _avail = info['available']!; });
    }
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  int get _used => _total > _avail ? _total - _avail : 0;
  double get _pct => _total > 0 ? (_used / _total).clamp(0.0, 1.0) : 0;

  String _gb(int b) {
    final g = b / (1024 * 1024 * 1024);
    return g >= 1 ? '${g.toStringAsFixed(1)} GB' : '${(b / (1024 * 1024)).toStringAsFixed(0)} MB';
  }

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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [
            const Icon(Icons.memory_rounded, color: C.textDim, size: 16),
            const SizedBox(width: 6),
            const Text('RAM',
                style: TextStyle(color: C.textDim, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
          ]),
          const SizedBox(height: 12),
          Text(_gb(_used),
              style: const TextStyle(color: C.white, fontSize: 28,
                  fontWeight: FontWeight.w900)),
          Text('of ${_gb(_total)}',
              style: const TextStyle(color: C.textDim, fontSize: 12)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _pct,
              minHeight: 5,
              backgroundColor: C.white.withValues(alpha: 0.08),
              valueColor: AlwaysStoppedAnimation(
                  _pct > 0.85 ? C.red : _pct > 0.7 ? Colors.amber : C.white),
            ),
          ),
          const SizedBox(height: 4),
          Text('${(_pct * 100).toStringAsFixed(0)}% used',
              style: const TextStyle(color: C.textDim, fontSize: 10)),
        ],
      ),
    );
  }
}
