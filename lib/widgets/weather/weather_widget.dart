import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app_colors.dart';

class WeatherWidget extends StatelessWidget {
  const WeatherWidget({super.key});

  static const _forecast = [
    {'day': 'SUN', 'icon': Icons.wb_sunny_rounded, 'hi': '28', 'lo': '18'},
    {'day': 'MON', 'icon': Icons.wb_sunny_rounded, 'hi': '26', 'lo': '17'},
    {'day': 'TUE', 'icon': Icons.cloud_rounded, 'hi': '22', 'lo': '15'},
    {'day': 'WED', 'icon': Icons.thunderstorm_rounded, 'hi': '19', 'lo': '13'},
    {'day': 'THU', 'icon': Icons.wb_cloudy_rounded, 'hi': '21', 'lo': '14'},
    {'day': 'FRI', 'icon': Icons.wb_sunny_rounded, 'hi': '25', 'lo': '16'},
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr =
        DateFormat('EEE, MMM d').format(now).toUpperCase();

    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.wb_sunny_rounded, color: Colors.amber, size: 18),
            const SizedBox(width: 6),
            const Text('WEATHER',
                style: TextStyle(color: C.textDim, fontSize: 10,
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
            const Spacer(),
            Text(dateStr,
                style: const TextStyle(color: C.textDim, fontSize: 10)),
          ]),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('13°',
                style: TextStyle(color: C.white, fontSize: 64,
                    fontWeight: FontWeight.w100, height: 1)),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Sunny', style: TextStyle(color: C.white, fontSize: 18,
                    fontWeight: FontWeight.w300)),
                Text('H: 25°  L: 10°',
                    style: const TextStyle(color: C.textDim, fontSize: 12)),
                const Text('Palanpur', style: TextStyle(color: C.textDim, fontSize: 11)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          Container(height: 1, color: C.border),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: _forecast.map((f) => _dayCol(f)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _dayCol(Map<String, Object> f) {
    return Column(children: [
      Text(f['day'] as String,
          style: const TextStyle(color: C.textDim, fontSize: 10,
              fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      Icon(f['icon'] as IconData, color: Colors.amber, size: 16),
      const SizedBox(height: 4),
      Text('${f['hi']}°',
          style: const TextStyle(color: C.white, fontSize: 12,
              fontWeight: FontWeight.bold)),
      Text('${f['lo']}°',
          style: const TextStyle(color: C.textDim, fontSize: 11)),
    ]);
  }
}
