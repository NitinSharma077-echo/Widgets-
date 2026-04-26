import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum _Activity { music, timer, workout, delivery }

class OneUINowBarWidget extends StatefulWidget {
  const OneUINowBarWidget({super.key});
  @override
  State<OneUINowBarWidget> createState() => _State();
}

class _State extends State<OneUINowBarWidget>
    with SingleTickerProviderStateMixin {
  _Activity _activity = _Activity.music;
  int _timerSec = 357; // 5m 57s countdown
  bool _timerRunning = true;
  Timer? _ticker;
  late AnimationController _musicPulse;

  @override
  void initState() {
    super.initState();
    _musicPulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _timerRunning && _timerSec > 0) {
        setState(() => _timerSec--);
      }
    });
  }

  @override
  void dispose() {
    _musicPulse.dispose();
    _ticker?.cancel();
    super.dispose();
  }

  String get _timerLabel {
    final m = _timerSec ~/ 60;
    final s = _timerSec % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Activity selector tabs
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: _Activity.values.map((a) {
          final selected = a == _activity;
          return GestureDetector(
            onTap: () => setState(() => _activity = a),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? _accentFor(a)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(_labelFor(a), style: GoogleFonts.nunito(
                  color: selected ? Colors.white : Colors.white38,
                  fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          );
        }).toList()),
      ),
      // Now Bar strip
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween(
                    begin: const Offset(0.04, 0), end: Offset.zero)
                .animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_activity),
          child: _buildBar(),
        ),
      ),
    ]);
  }

  Widget _buildBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
            color: _accentFor(_activity).withValues(alpha: 0.25)),
        boxShadow: [BoxShadow(
          color: _accentFor(_activity).withValues(alpha: 0.15),
          blurRadius: 16, offset: const Offset(0, 4),
        )],
      ),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: switch (_activity) {
        _Activity.music => _musicBar(),
        _Activity.timer => _timerBar(),
        _Activity.workout => _workoutBar(),
        _Activity.delivery => _deliveryBar(),
      },
    );
  }

  Widget _musicBar() {
    return Row(children: [
      // Animated waveform
      AnimatedBuilder(
        animation: _musicPulse,
        builder: (_, _) => Row(
          children: List.generate(5, (i) {
            final h = 8 + (i % 3 == 0 ? _musicPulse.value : (1 - _musicPulse.value)) * 16;
            return Container(
              width: 3, height: h,
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: const Color(0xFF1DB954),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('The Other Side', style: GoogleFonts.nunito(
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        Text('Akuvi • Spotify', style: GoogleFonts.nunito(
            color: Colors.white38, fontSize: 11)),
      ])),
      _ctlBtn(Icons.skip_previous_rounded, Colors.white54),
      const SizedBox(width: 4),
      Container(
        width: 36, height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFF1DB954), shape: BoxShape.circle),
        child: const Icon(Icons.pause_rounded, color: Colors.white, size: 20),
      ),
      const SizedBox(width: 4),
      _ctlBtn(Icons.skip_next_rounded, Colors.white54),
    ]);
  }

  Widget _timerBar() {
    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: const Color(0xFFFF7043).withValues(alpha: 0.4), width: 2),
        ),
        child: Center(
          child: Text(_timerLabel, style: GoogleFonts.nunito(
              color: const Color(0xFFFF7043), fontSize: 11,
              fontWeight: FontWeight.w800)),
        ),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Kitchen Timer', style: GoogleFonts.nunito(
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        Text(_timerRunning ? 'Running' : 'Paused', style: GoogleFonts.nunito(
            color: Colors.white38, fontSize: 11)),
      ])),
      GestureDetector(
        onTap: () => setState(() => _timerRunning = !_timerRunning),
        child: Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFFFF7043).withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _timerRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: const Color(0xFFFF7043), size: 20),
        ),
      ),
      const SizedBox(width: 8),
      _ctlBtn(Icons.stop_rounded, Colors.white38),
    ]);
  }

  Widget _workoutBar() {
    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEF5350), Color(0xFFFF7043)],
            begin: Alignment.topLeft, end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.directions_run_rounded,
            color: Colors.white, size: 20),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Outdoor Run', style: GoogleFonts.nunito(
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        Text('2.4 km  •  18:32  •  142 bpm', style: GoogleFonts.nunito(
            color: Colors.white38, fontSize: 11)),
      ])),
      _ctlBtn(Icons.pause_rounded, const Color(0xFFEF5350)),
    ]);
  }

  Widget _deliveryBar() {
    return Row(children: [
      Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: const Color(0xFF9C27B0).withValues(alpha: 0.15),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.delivery_dining_rounded,
            color: Color(0xFFCE93D8), size: 22),
      ),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Order on the way', style: GoogleFonts.nunito(
            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
        Text('Arriving in ~12 min  •  Swiggy', style: GoogleFonts.nunito(
            color: Colors.white38, fontSize: 11)),
      ])),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF9C27B0).withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text('TRACK', style: GoogleFonts.nunito(
            color: const Color(0xFFCE93D8),
            fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
      ),
    ]);
  }

  Widget _ctlBtn(IconData icon, Color color) => Icon(icon, color: color, size: 24);

  Color _accentFor(_Activity a) => switch (a) {
    _Activity.music => const Color(0xFF1DB954),
    _Activity.timer => const Color(0xFFFF7043),
    _Activity.workout => const Color(0xFFEF5350),
    _Activity.delivery => const Color(0xFF9C27B0),
  };

  String _labelFor(_Activity a) => switch (a) {
    _Activity.music => 'Music',
    _Activity.timer => 'Timer',
    _Activity.workout => 'Workout',
    _Activity.delivery => 'Delivery',
  };
}
