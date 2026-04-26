import 'dart:async';
import 'dart:math';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class OneUIBatteryWidget extends StatefulWidget {
  const OneUIBatteryWidget({super.key});
  @override
  State<OneUIBatteryWidget> createState() => _State();
}

class _State extends State<OneUIBatteryWidget> {
  final _battery = Battery();
  int _phoneLevel = 0;
  BatteryState _phoneState = BatteryState.unknown;
  StreamSubscription<BatteryState>? _sub;

  // Simulated accessory levels
  final int _watchLevel = 68;
  final int _earbudsLeft = 82;
  final int _earbudsRight = 79;

  @override
  void initState() {
    super.initState();
    _refresh();
    _sub = _battery.onBatteryStateChanged.listen((_) => _refresh());
  }

  Future<void> _refresh() async {
    final lv = await _battery.batteryLevel;
    final st = await _battery.batteryState;
    if (mounted) setState(() { _phoneLevel = lv; _phoneState = st; });
  }

  @override
  void dispose() { _sub?.cancel(); super.dispose(); }

  bool get _charging => _phoneState == BatteryState.charging;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 18, offset: const Offset(0, 4),
        )],
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text('Battery', style: GoogleFonts.nunito(
              color: Colors.black54, fontSize: 12, fontWeight: FontWeight.w700)),
          const Spacer(),
          if (_charging)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(children: [
                const Icon(Icons.bolt_rounded, color: Colors.green, size: 12),
                const SizedBox(width: 2),
                Text('Charging', style: GoogleFonts.nunito(
                    color: Colors.green, fontSize: 10, fontWeight: FontWeight.w700)),
              ]),
            ),
        ]),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _ring(_phoneLevel, _charging ? Colors.green : _levelColor(_phoneLevel),
                Icons.smartphone_rounded, 'Phone'),
            _ring(_watchLevel, _levelColor(_watchLevel),
                Icons.watch_rounded, 'Watch'),
            _ring((_earbudsLeft + _earbudsRight) ~/ 2, const Color(0xFF9C27B0),
                Icons.headphones_rounded, 'Buds'),
          ],
        ),
        const SizedBox(height: 16),
        Container(height: 1, color: Colors.black.withValues(alpha: 0.06)),
        const SizedBox(height: 14),
        // List style detail
        _detail('Phone', _phoneLevel, _charging ? Colors.green : _levelColor(_phoneLevel),
            _charging ? 'Charging' : null),
        const SizedBox(height: 8),
        _detail('Galaxy Watch', _watchLevel, _levelColor(_watchLevel), null),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.headphones_rounded, color: Colors.black38, size: 14),
          const SizedBox(width: 8),
          Text('Buds', style: GoogleFonts.nunito(
              color: Colors.black54, fontSize: 12)),
          const Spacer(),
          Text('L: $_earbudsLeft%', style: GoogleFonts.nunito(
              color: const Color(0xFF9C27B0), fontSize: 12,
              fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Text('R: $_earbudsRight%', style: GoogleFonts.nunito(
              color: const Color(0xFF9C27B0), fontSize: 12,
              fontWeight: FontWeight.w700)),
        ]),
      ]),
    );
  }

  Widget _ring(int level, Color color, IconData icon, String label) {
    return Column(children: [
      SizedBox(
        width: 72, height: 72,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: level / 100),
          duration: const Duration(milliseconds: 1000),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => CustomPaint(
            painter: _RingPainter(fill: v, color: color),
            child: Center(child: Icon(icon, color: color, size: 22)),
          ),
        ),
      ),
      const SizedBox(height: 6),
      Text('$level%', style: GoogleFonts.nunito(
          color: color, fontSize: 14, fontWeight: FontWeight.w800)),
      Text(label, style: GoogleFonts.nunito(
          color: Colors.black38, fontSize: 10)),
    ]);
  }

  Widget _detail(String name, int level, Color color, String? badge) {
    return Row(children: [
      Icon(_icon(name), color: Colors.black38, size: 14),
      const SizedBox(width: 8),
      Text(name, style: GoogleFonts.nunito(color: Colors.black54, fontSize: 12)),
      const SizedBox(width: 6),
      if (badge != null)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(badge, style: GoogleFonts.nunito(
              color: color, fontSize: 9, fontWeight: FontWeight.w700)),
        ),
      const Spacer(),
      SizedBox(
        width: 90,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: level / 100),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => LinearProgressIndicator(
              value: v, minHeight: 6,
              backgroundColor: Colors.black.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text('$level%', style: GoogleFonts.nunito(
          color: color, fontSize: 12, fontWeight: FontWeight.w800)),
    ]);
  }

  IconData _icon(String name) => name == 'Phone'
      ? Icons.smartphone_rounded
      : Icons.watch_rounded;

  Color _levelColor(int level) => level >= 50
      ? Colors.green
      : level >= 25
          ? Colors.orange
          : Colors.red;
}

class _RingPainter extends CustomPainter {
  final double fill;
  final Color color;
  const _RingPainter({required this.fill, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = min(cx, cy) - 4;
    const stroke = 7.0;
    const start = -pi / 2;
    const full = 2 * pi;

    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
        start, full, false,
        Paint()
          ..color = color.withValues(alpha: 0.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke);

    if (fill > 0) {
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r),
          start, full * fill, false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.fill != fill;
}
