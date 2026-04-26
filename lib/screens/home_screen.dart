import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../widgets/battery/battery_widget.dart';
import '../widgets/clock/analog_clock.dart';
import '../widgets/clock/digital_clock.dart';
import '../widgets/clock/dot_matrix_clock.dart';
import '../widgets/date/date_widgets.dart';
import '../widgets/fitness/steps_widget.dart';
import '../widgets/music/music_player.dart';
import '../widgets/notes/note_widget.dart';
import '../widgets/quotes/quote_widget.dart';
import '../widgets/system/system_widgets.dart';
import '../widgets/toggles/quick_toggles.dart';
import '../widgets/weather/weather_widget.dart';
// Nothing OS
import '../widgets/nothing_os/nothing_weather_widget.dart';
import '../widgets/nothing_os/nothing_pedometer_widget.dart';
import '../widgets/nothing_os/nothing_screen_time_widget.dart';
import '../widgets/nothing_os/nothing_battery_widget.dart';
import '../widgets/nothing_os/nothing_quick_look_widget.dart';
import '../widgets/nothing_os/nothing_media_widget.dart';
// One UI
import '../widgets/one_ui/one_ui_clock_widget.dart';
import '../widgets/one_ui/one_ui_weather_widget.dart';
import '../widgets/one_ui/one_ui_calendar_widget.dart';
import '../widgets/one_ui/one_ui_battery_widget.dart';
import '../widgets/one_ui/one_ui_health_widget.dart';
import '../widgets/one_ui/one_ui_now_bar_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _appBar(),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // ── CLOCK ─────────────────────────────────────────────────
                  _header(Icons.access_time_rounded, 'CLOCK'),
                  _row2(const AnalogClockWidget(), const DotMatrixClockWidget(), height: 180),
                  const SizedBox(height: 10),
                  SizedBox(height: 90, child: const DigitalClockWidget()),
                  const SizedBox(height: 10),
                  _row2(const AnalogClockWidget(whiteCard: true), const MinimalTimeWidget(), height: 170),
                  const SizedBox(height: 10),
                  SizedBox(height: 90, child: const DigitalClockWidget(redCard: true)),

                  // ── DATE ──────────────────────────────────────────────────
                  _header(Icons.calendar_today_rounded, 'DATE & CALENDAR'),
                  _row2(const DateBadgeWidget(), const MiniCalendarWidget(), height: 220),

                  // ── BATTERY ───────────────────────────────────────────────
                  _header(Icons.battery_charging_full_rounded, 'BATTERY & POWER'),
                  _row2(const BatteryArcWidget(), const BatteryDualWidget(), height: 200),

                  // ── SYSTEM ────────────────────────────────────────────────
                  _header(Icons.memory_rounded, 'SYSTEM'),
                  _row2(const StorageWidget(), const RamWidget(), height: 170),

                  // ── QUICK CONTROLS ────────────────────────────────────────
                  _header(Icons.grid_view_rounded, 'QUICK CONTROLS'),
                  const QuickTogglesWidget(),

                  // ── MUSIC ─────────────────────────────────────────────────
                  _header(Icons.music_note_rounded, 'MEDIA'),
                  const MusicPlayerWidget(),

                  // ── WEATHER ───────────────────────────────────────────────
                  _header(Icons.wb_sunny_rounded, 'WEATHER'),
                  const WeatherWidget(),

                  // ── FITNESS ───────────────────────────────────────────────
                  _header(Icons.directions_walk_rounded, 'FITNESS'),
                  const StepsWidget(),

                  // ── NOTES ─────────────────────────────────────────────────
                  _header(Icons.sticky_note_2_rounded, 'NOTES'),
                  const NoteWidget(),

                  // ── QUOTES ────────────────────────────────────────────────
                  _header(Icons.format_quote_rounded, 'QUOTES'),
                  const QuoteWidget(),

                  // ═══════════════════════════════════════════════════════════
                  // NOTHING OS STYLE
                  // ═══════════════════════════════════════════════════════════
                  _sectionDivider('NOTHING OS', const Color(0xFFCC2200)),

                  _header(Icons.wb_sunny_rounded, 'WEATHER — NOTHING OS'),
                  const NothingWeatherWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.directions_walk_rounded, 'FITNESS — NOTHING OS'),
                  const NothingPedometerWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.battery_charging_full_rounded, 'BATTERY & SCREEN TIME — NOTHING OS'),
                  _row2(const NothingBatteryWidget(), const NothingScreenTimeWidget(), height: 220),
                  const SizedBox(height: 10),

                  _header(Icons.music_note_rounded, 'MEDIA — NOTHING OS'),
                  const NothingMediaWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.event_note_rounded, 'QUICK LOOK — NOTHING OS'),
                  const NothingQuickLookWidget(),

                  // ═══════════════════════════════════════════════════════════
                  // ONE UI STYLE
                  // ═══════════════════════════════════════════════════════════
                  _sectionDivider('ONE UI 7', const Color(0xFF1565C0)),

                  _header(Icons.access_time_rounded, 'CLOCK — ONE UI'),
                  const OneUIClockWidget(),
                  const SizedBox(height: 10),
                  const OneUIDualClockWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.wb_sunny_rounded, 'WEATHER — ONE UI'),
                  const OneUIWeatherWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.calendar_today_rounded, 'CALENDAR — ONE UI'),
                  _row2(const OneUICalendarCountdownWidget(), const OneUICalendarMonthWidget(), height: 380),
                  const SizedBox(height: 10),

                  _header(Icons.battery_charging_full_rounded, 'BATTERY — ONE UI'),
                  const OneUIBatteryWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.favorite_rounded, 'HEALTH — ONE UI'),
                  const OneUIHealthWidget(),
                  const SizedBox(height: 10),

                  _header(Icons.live_tv_rounded, 'NOW BAR — ONE UI'),
                  const OneUINowBarWidget(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── helpers ────────────────────────────────────────────────────────────────

  Widget _appBar() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
        child: Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Device Widgets',
                style: TextStyle(color: C.white, fontSize: 22,
                    fontWeight: FontWeight.w900, letterSpacing: -0.5)),
            Text('Live widget showcase',
                style: TextStyle(color: C.white.withValues(alpha: 0.35),
                    fontSize: 12)),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: C.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.widgets_rounded, color: C.white, size: 20),
          ),
        ]),
      ),
    );
  }

  Widget _header(IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(children: [
        Icon(icon, color: C.red, size: 14),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(color: C.textDim, fontSize: 11,
                fontWeight: FontWeight.w700, letterSpacing: 2)),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: C.border)),
      ]),
    );
  }

  Widget _sectionDivider(String label, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 4),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 12,
                  fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Container(height: 1, color: accent.withValues(alpha: 0.2))),
      ]),
    );
  }

  Widget _row2(Widget left, Widget right, {required double height}) {
    return SizedBox(
      height: height,
      child: Row(children: [
        Expanded(child: left),
        const SizedBox(width: 10),
        Expanded(child: right),
      ]),
    );
  }
}
