import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../app_colors.dart';

class StepsWidget extends StatefulWidget {
  const StepsWidget({super.key});
  @override
  State<StepsWidget> createState() => _StepsState();
}

class _StepsState extends State<StepsWidget> {
  int _steps = 3200;
  final int _goal = 10000;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Simulate occasional step increments
    _timer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted) setState(() => _steps = min(_steps + Random().nextInt(5), _goal));
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  double get _pct => _steps / _goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(
            width: 72, height: 72,
            child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(
                value: _pct,
                strokeWidth: 6,
                backgroundColor: C.white.withValues(alpha: 0.07),
                valueColor: const AlwaysStoppedAnimation(C.red),
                strokeCap: StrokeCap.round,
              ),
              const Icon(Icons.directions_walk_rounded,
                  color: C.white, size: 28),
            ]),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('FITNESS',
                  style: TextStyle(color: C.textDim, fontSize: 10,
                      fontWeight: FontWeight.w700, letterSpacing: 2)),
              const SizedBox(height: 4),
              Text(
                _steps.toString().replaceAllMapped(
                    RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},'),
                style: const TextStyle(color: C.white, fontSize: 32,
                    fontWeight: FontWeight.w900, height: 1),
              ),
              const Text('TOTAL STEPS TODAY',
                  style: TextStyle(color: C.textDim, fontSize: 10,
                      letterSpacing: 1)),
              const SizedBox(height: 8),
              Row(children: [
                _stat('GOAL', '$_goal'),
                const SizedBox(width: 16),
                _stat('LEFT', '${_goal - _steps}'),
                const SizedBox(width: 16),
                _stat('DONE', '${(_pct * 100).toStringAsFixed(0)}%'),
              ]),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: const TextStyle(color: C.white, fontSize: 13,
          fontWeight: FontWeight.w700)),
      Text(label, style: const TextStyle(color: C.textDim, fontSize: 9,
          letterSpacing: 1)),
    ],
  );
}
