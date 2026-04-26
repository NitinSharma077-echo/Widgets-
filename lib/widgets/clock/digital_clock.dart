import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../app_colors.dart';

/// Large clean digital clock — white text on dark or dark on white.
class DigitalClockWidget extends StatefulWidget {
  final bool redCard;
  const DigitalClockWidget({super.key, this.redCard = false});

  @override
  State<DigitalClockWidget> createState() => _DigitalClockState();
}

class _DigitalClockState extends State<DigitalClockWidget> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('HH:mm').format(_now);
    final secStr = DateFormat('ss').format(_now);
    final dayStr = DateFormat('EEE').format(_now).toUpperCase();
    final dateStr = DateFormat('dd MMM').format(_now).toUpperCase();
    final bg = widget.redCard ? C.red : C.cardDark;
    final fg = C.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: widget.redCard ? C.red : C.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            timeStr,
            style: GoogleFonts.orbitron(
              fontSize: 46,
              fontWeight: FontWeight.w700,
              color: fg,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              secStr,
              style: GoogleFonts.orbitron(
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: fg.withValues(alpha: 0.5),
              ),
            ),
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(dayStr,
                  style: TextStyle(
                      color: fg.withValues(alpha: 0.5),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2)),
              Text(dateStr,
                  style: TextStyle(
                      color: fg,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact time-only pill widget — fits side by side.
class MinimalTimeWidget extends StatefulWidget {
  const MinimalTimeWidget({super.key});

  @override
  State<MinimalTimeWidget> createState() => _MinimalTimeState();
}

class _MinimalTimeState extends State<MinimalTimeWidget> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = DateFormat('HH').format(_now);
    final m = DateFormat('mm').format(_now);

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
          _block(h),
          Container(height: 3, color: C.red, margin: const EdgeInsets.symmetric(vertical: 6)),
          _block(m),
        ],
      ),
    );
  }

  Widget _block(String val) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: C.cardDark2,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            val,
            style: GoogleFonts.orbitron(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: C.white,
              letterSpacing: 4,
            ),
          ),
        ),
      );
}
