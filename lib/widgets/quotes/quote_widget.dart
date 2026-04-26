import 'dart:math';
import 'package:flutter/material.dart';
import '../../app_colors.dart';

class QuoteWidget extends StatefulWidget {
  const QuoteWidget({super.key});
  @override
  State<QuoteWidget> createState() => _QuoteState();
}

class _QuoteState extends State<QuoteWidget> {
  static const _quotes = [
    ("Don't count the days; make the days count.", "Muhammad Ali"),
    ("The only way to do great work is to love what you do.", "Steve Jobs"),
    ("It always seems impossible until it's done.", "Nelson Mandela"),
    ("In the middle of difficulty lies opportunity.", "Albert Einstein"),
    ("Life is what happens when you're busy making other plans.", "John Lennon"),
    ("The future belongs to those who believe in the beauty of their dreams.", "Eleanor Roosevelt"),
    ("Success is not final, failure is not fatal.", "Winston Churchill"),
  ];

  int _idx = 0;

  void _next() => setState(() => _idx = (_idx + 1) % _quotes.length);
  void _random() => setState(() => _idx = Random().nextInt(_quotes.length));

  @override
  Widget build(BuildContext context) {
    final (quote, author) = _quotes[_idx];
    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('"',
                style: TextStyle(color: C.red, fontSize: 32,
                    fontWeight: FontWeight.w900, height: 1)),
            const Spacer(),
            GestureDetector(
              onTap: _random,
              child: const Icon(Icons.shuffle_rounded,
                  color: C.textDim, size: 18),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _next,
              child: const Icon(Icons.arrow_forward_rounded,
                  color: C.textDim, size: 18),
            ),
          ]),
          const SizedBox(height: 4),
          Text(quote,
              style: const TextStyle(color: C.white, fontSize: 15,
                  fontWeight: FontWeight.w300, height: 1.6)),
          const SizedBox(height: 12),
          Text('— $author',
              style: const TextStyle(color: C.red, fontSize: 12,
                  fontWeight: FontWeight.w600, letterSpacing: 0.5)),
        ],
      ),
    );
  }
}
