import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app_colors.dart';

/// Large date-number badge (like "27" in big text + day name)
class DateBadgeWidget extends StatefulWidget {
  const DateBadgeWidget({super.key});

  @override
  State<DateBadgeWidget> createState() => _DateBadgeState();
}

class _DateBadgeState extends State<DateBadgeWidget> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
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
    final day = _now.day.toString();
    final dayName = DateFormat('EEE').format(_now).toUpperCase();
    final month = DateFormat('MMM').format(_now).toUpperCase();
    final year = _now.year.toString();

    return Container(
      decoration: BoxDecoration(
        color: C.cardWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.borderLight),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            day,
            style: const TextStyle(
              fontSize: 72,
              fontWeight: FontWeight.w900,
              color: C.black,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dayName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: C.red,
              letterSpacing: 4,
            ),
          ),
          Text(
            '$month $year',
            style: TextStyle(
              fontSize: 11,
              color: C.black.withValues(alpha: 0.4),
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mini calendar grid showing current month
class MiniCalendarWidget extends StatefulWidget {
  const MiniCalendarWidget({super.key});

  @override
  State<MiniCalendarWidget> createState() => _MiniCalendarState();
}

class _MiniCalendarState extends State<MiniCalendarWidget> {
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
  }

  List<DateTime?> _buildDays() {
    final first = DateTime(_now.year, _now.month, 1);
    final startOffset = first.weekday % 7; // 0=Sun
    final daysInMonth = DateTime(_now.year, _now.month + 1, 0).day;
    final cells = <DateTime?>[];
    for (int i = 0; i < startOffset; i++) { cells.add(null); }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_now.year, _now.month, d));
    }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final days = _buildDays();
    final monthYear =
        DateFormat('MMMM yyyy').format(_now).toUpperCase();
    const headers = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(monthYear,
                  style: const TextStyle(
                      color: C.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1)),
              Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: C.red, shape: BoxShape.circle)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: headers
                .map((h) => Expanded(
                      child: Center(
                        child: Text(h,
                            style: TextStyle(
                                color: C.white.withValues(alpha: 0.3),
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          ...List.generate((days.length / 7).ceil(), (week) {
            return Row(
              children: List.generate(7, (col) {
                final idx = week * 7 + col;
                if (idx >= days.length) {
                  return const Expanded(child: SizedBox(height: 24));
                }
                final d = days[idx];
                final isToday = d != null && d.day == _now.day;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Center(
                      child: d == null
                          ? const SizedBox(height: 24)
                          : Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: isToday ? C.red : Colors.transparent,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${d.day}',
                                  style: TextStyle(
                                    color: isToday
                                        ? C.white
                                        : C.white.withValues(alpha: 0.7),
                                    fontSize: 10,
                                    fontWeight: isToday
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}
