import 'dart:async';
import 'package:flutter/material.dart';
import '../../app_colors.dart';

class MusicPlayerWidget extends StatefulWidget {
  const MusicPlayerWidget({super.key});
  @override
  State<MusicPlayerWidget> createState() => _MusicPlayerState();
}

class _MusicPlayerState extends State<MusicPlayerWidget>
    with SingleTickerProviderStateMixin {
  bool _playing = false;
  double _progress = 0.35;
  Timer? _ticker;
  late AnimationController _spin;

  final _tracks = const [
    {'title': 'The other side', 'artist': 'Akuvi', 'duration': '3:42'},
    {'title': 'Blinding Lights', 'artist': 'The Weeknd', 'duration': '3:20'},
    {'title': 'Starboy', 'artist': 'The Weeknd', 'duration': '3:50'},
  ];
  int _track = 0;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this,
        duration: const Duration(seconds: 8))..repeat();
    _spin.stop();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _spin.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _spin.repeat();
      _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
        if (mounted) setState(() => _progress = (_progress + 0.002).clamp(0, 1));
      });
    } else {
      _spin.stop();
      _ticker?.cancel();
    }
  }

  void _next() => setState(() { _track = (_track + 1) % _tracks.length; _progress = 0; });
  void _prev() => setState(() { _track = (_track - 1 + _tracks.length) % _tracks.length; _progress = 0; });

  @override
  Widget build(BuildContext context) {
    final t = _tracks[_track];
    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              // Spinning album art
              AnimatedBuilder(
                animation: _spin,
                builder: (_, child) => Transform.rotate(
                  angle: _spin.value * 2 * 3.14159,
                  child: child,
                ),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: C.cardDark2,
                    border: Border.all(color: C.red, width: 2),
                  ),
                  child: const Icon(Icons.music_note_rounded,
                      color: C.white, size: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t['title']!,
                        style: const TextStyle(color: C.white, fontSize: 14,
                            fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis),
                    Text(t['artist']!,
                        style: const TextStyle(color: C.textDim, fontSize: 12)),
                  ],
                ),
              ),
              Text(t['duration']!,
                  style: const TextStyle(color: C.textDim, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              activeTrackColor: C.white,
              inactiveTrackColor: C.white.withValues(alpha: 0.12),
              thumbColor: C.white,
              overlayShape: SliderComponentShape.noOverlay,
            ),
            child: Slider(
              value: _progress,
              onChanged: (v) => setState(() => _progress = v),
            ),
          ),
          const SizedBox(height: 4),
          // Controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _btn(Icons.skip_previous_rounded, _prev),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: 48, height: 48,
                  decoration: const BoxDecoration(
                      color: C.white, shape: BoxShape.circle),
                  child: Icon(_playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: C.black, size: 26),
                ),
              ),
              const SizedBox(width: 16),
              _btn(Icons.skip_next_rounded, _next),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Icon(icon, color: C.textDim, size: 28),
  );
}
