import 'package:flutter/material.dart';
import 'base_widget_card.dart';

class ScreenInfoWidget extends StatelessWidget {
  const ScreenInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final size = mq.size;
    final dpr = mq.devicePixelRatio;
    final physW = (size.width * dpr).toStringAsFixed(0);
    final physH = (size.height * dpr).toStringAsFixed(0);
    final brightness = mq.platformBrightness;

    return BaseWidgetCard(
      accentColor: const Color(0xFFFF7043),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF7043).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.phone_android_rounded,
                  color: Color(0xFFFF7043),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Screen Info',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _row('Resolution', '$physW × $physH px'),
          const SizedBox(height: 10),
          _row('Logical Size',
              '${size.width.toStringAsFixed(0)} × ${size.height.toStringAsFixed(0)} dp'),
          const SizedBox(height: 10),
          _row('Pixel Ratio', '${dpr.toStringAsFixed(2)}x'),
          const SizedBox(height: 10),
          _row('Text Scale', '${mq.textScaler.scale(1).toStringAsFixed(2)}x'),
          const SizedBox(height: 10),
          _row('Theme', brightness == Brightness.dark ? 'Dark' : 'Light'),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.45), fontSize: 12),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
