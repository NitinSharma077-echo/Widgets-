import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

// ── Countdown to next event ───────────────────────────────────────────────────
class OneUICalendarCountdownWidget extends StatelessWidget {
  const OneUICalendarCountdownWidget({super.key});

  static final _events = [
    _Ev('Team Offsite', DateTime(2026, 5, 2)),
    _Ev('Birthday Party', DateTime(2026, 5, 10)),
    _Ev('Vacation', DateTime(2026, 5, 20)),
  ];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = _events
        .where((e) => e.date.isAfter(now))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final next = upcoming.isNotEmpty ? upcoming.first : _events.last;
    final days = next.date.difference(now).inDays + 1;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 16, offset: const Offset(0, 4),
        )],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1565C0).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('COUNTDOWN', style: GoogleFonts.nunito(
                color: const Color(0xFF1565C0),
                fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
          ),
          const Spacer(),
          Icon(Icons.event_rounded, color: Colors.black26, size: 18),
        ]),
        const SizedBox(height: 16),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: days.toDouble()),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => Text(
            '${v.round()}',
            style: GoogleFonts.nunito(
                color: const Color(0xFF0D47A1),
                fontSize: 64, fontWeight: FontWeight.w900, height: 1),
          ),
        ),
        Text('DAYS', style: GoogleFonts.nunito(
            color: Colors.black38, fontSize: 12,
            fontWeight: FontWeight.w800, letterSpacing: 3)),
        const SizedBox(height: 12),
        Container(height: 1, color: Colors.black.withValues(alpha: 0.06)),
        const SizedBox(height: 12),
        Text(next.title, style: GoogleFonts.nunito(
            color: Colors.black87, fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        Text(DateFormat('EEE, MMM d').format(next.date),
            style: GoogleFonts.nunito(color: Colors.black45, fontSize: 12)),
        const SizedBox(height: 12),
        // Mini upcoming list
        ...upcoming.skip(1).take(2).map((e) {
          final d = e.date.difference(now).inDays + 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text('$d',
                      style: GoogleFonts.nunito(
                          color: const Color(0xFF1565C0),
                          fontSize: 12, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(e.title, style: GoogleFonts.nunito(
                    color: Colors.black54, fontSize: 12)),
              ),
            ]),
          );
        }),
      ]),
    );
  }
}

// ── Full month grid ───────────────────────────────────────────────────────────
class OneUICalendarMonthWidget extends StatelessWidget {
  const OneUICalendarMonthWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final startWeekday = firstDay.weekday % 7; // 0=Sun

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.07),
          blurRadius: 16, offset: const Offset(0, 4),
        )],
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(children: [
        // Month header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(DateFormat('MMMM yyyy').format(now),
                style: GoogleFonts.nunito(
                    color: Colors.black87, fontSize: 16,
                    fontWeight: FontWeight.w800)),
            Row(children: [
              _navBtn(Icons.chevron_left_rounded),
              const SizedBox(width: 4),
              _navBtn(Icons.chevron_right_rounded),
            ]),
          ],
        ),
        const SizedBox(height: 12),
        // Day labels
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((d) =>
              SizedBox(
                width: 32,
                child: Text(d,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                        color: Colors.black38, fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
          ).toList(),
        ),
        const SizedBox(height: 8),
        // Grid
        Wrap(
          children: [
            ...List.generate(startWeekday, (_) => const SizedBox(width: 32, height: 32)),
            ...List.generate(daysInMonth, (i) {
              final day = i + 1;
              final isToday = day == now.day;
              final hasEvent = [3, 8, 15, 22].contains(day);
              return Container(
                width: 32, height: 34,
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 26, height: 26,
                      decoration: isToday
                          ? const BoxDecoration(
                              color: Color(0xFF1565C0),
                              shape: BoxShape.circle)
                          : null,
                      child: Center(
                        child: Text('$day',
                            style: GoogleFonts.nunito(
                                color: isToday
                                    ? Colors.white
                                    : day == 0 || day % 7 == 1
                                        ? const Color(0xFFE53935)
                                        : Colors.black87,
                                fontSize: 12,
                                fontWeight: isToday
                                    ? FontWeight.w800
                                    : FontWeight.w500)),
                      ),
                    ),
                    if (hasEvent)
                      Container(
                        width: 4, height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isToday
                              ? Colors.white.withValues(alpha: 0.7)
                              : const Color(0xFF1565C0),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
      ]),
    );
  }

  Widget _navBtn(IconData icon) => Container(
    width: 28, height: 28,
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Icon(icon, size: 18, color: Colors.black54),
  );
}

class _Ev {
  final String title;
  final DateTime date;
  _Ev(this.title, this.date);
}
