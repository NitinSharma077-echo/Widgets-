import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_colors.dart';
import 'nothing_dot_utils.dart';

class NothingQuickLookWidget extends StatefulWidget {
  const NothingQuickLookWidget({super.key});
  @override
  State<NothingQuickLookWidget> createState() => _State();
}

class _State extends State<NothingQuickLookWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;
  late DateTime _now;
  Timer? _clock;

  static const _events = [
    _Event('Team Meeting', '10:00 AM', 0),
    _Event('Lunch with Alex', '1:00 PM', 1),
    _Event('Code Review', '3:30 PM', 1),
    _Event('Gym', '6:00 PM', 2),
  ];

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _clock = Timer.periodic(const Duration(seconds: 30),
        (_) { if (mounted) setState(() => _now = DateTime.now()); });
  }

  @override
  void dispose() {
    _pulse.dispose();
    _clock?.cancel();
    super.dispose();
  }

  _Event get _next => _events.first;

  String _hoursUntil(_Event e) {
    final parts = e.time.split(' ');
    final hm = parts[0].split(':');
    var h = int.parse(hm[0]);
    final m = int.parse(hm[1]);
    if (parts[1] == 'PM' && h != 12) h += 12;
    final event = DateTime(_now.year, _now.month, _now.day, h, m);
    final diff = event.difference(_now);
    if (diff.isNegative) return 'NOW';
    if (diff.inMinutes < 60) return '${diff.inMinutes}M';
    return '${diff.inHours}H ${diff.inMinutes % 60}M';
  }

  @override
  Widget build(BuildContext context) {
    final until = _hoursUntil(_next);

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
            nDot('QUICK LOOK', r: 2.5, gap: 1.5, color: C.textDim, dim: 0),
            const Spacer(),
            AnimatedBuilder(
              animation: _pulse,
              builder: (_, _) => Container(
                width: 6, height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.red.withValues(alpha: 0.5 + _pulse.value * 0.5),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('NEXT EVENT', style: GoogleFonts.spaceMono(
                    color: C.textDimmer, fontSize: 9, letterSpacing: 2)),
                const SizedBox(height: 8),
                Text(_next.title, style: GoogleFonts.spaceMono(
                    color: C.white, fontSize: 15, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(_next.time, style: GoogleFonts.spaceMono(
                    color: C.textDim, fontSize: 12)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              nDot(until, r: 6, gap: 2, color: C.red),
              const SizedBox(height: 4),
              Text('FROM NOW', style: GoogleFonts.spaceMono(
                  color: C.textDimmer, fontSize: 9, letterSpacing: 1.5)),
            ]),
          ]),
          const SizedBox(height: 14),
          Container(height: 1, color: C.border),
          const SizedBox(height: 10),
          // Remaining events list
          ..._events.skip(1).map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Container(
                width: 4, height: 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: C.textDimmer,
                ),
              ),
              const SizedBox(width: 10),
              Text(e.title, style: GoogleFonts.spaceMono(
                  color: C.textDim, fontSize: 11)),
              const Spacer(),
              Text(e.time, style: GoogleFonts.spaceMono(
                  color: C.textDimmer, fontSize: 10)),
            ]),
          )),
        ],
      ),
    );
  }
}

class _Event {
  final String title;
  final String time;
  final int dayOffset;
  const _Event(this.title, this.time, this.dayOffset);
}
