import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_colors.dart';
import '../../services/device_service.dart';

class QuickTogglesWidget extends StatefulWidget {
  const QuickTogglesWidget({super.key});
  @override
  State<QuickTogglesWidget> createState() => _QuickTogglesState();
}

class _QuickTogglesState extends State<QuickTogglesWidget> {
  bool _torchOn = false;
  bool _vibOn = true;

  Future<void> _toggleTorch() async {
    final result = await DeviceService.toggleTorch(!_torchOn);
    if (mounted) setState(() => _torchOn = result ?? _torchOn);
  }

  void _toggleVibrate() {
    setState(() => _vibOn = !_vibOn);
    if (_vibOn) HapticFeedback.mediumImpact();
  }

  void _openSettings(String action) {
    DeviceService.openSettings(action);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: C.cardDark,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: C.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('QUICK CONTROLS',
              style: TextStyle(color: C.textDim, fontSize: 10,
                  fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _toggle(Icons.flashlight_on_rounded, 'Torch', _torchOn, _toggleTorch,
                  activeColor: Colors.amber),
              _toggle(Icons.vibration_rounded, 'Vibrate', _vibOn, _toggleVibrate),
              _toggle(Icons.wifi_rounded, 'Wi-Fi', false,
                  () => _openSettings('android.settings.WIFI_SETTINGS')),
              _toggle(Icons.bluetooth_rounded, 'Bluetooth', false,
                  () => _openSettings('android.settings.BLUETOOTH_SETTINGS')),
              _toggle(Icons.wifi_tethering_rounded, 'Hotspot', false,
                  () => _openSettings('android.settings.TETHER_SETTINGS')),
              _toggle(Icons.airplanemode_active_rounded, 'Airplane', false,
                  () => _openSettings('android.settings.AIRPLANE_MODE_SETTINGS')),
              _toggle(Icons.screen_rotation_rounded, 'Rotate', false,
                  () => _openSettings('android.settings.DISPLAY_SETTINGS')),
              _toggle(Icons.do_not_disturb_on_rounded, 'DND', false,
                  () => _openSettings('android.settings.SOUND_SETTINGS')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _toggle(IconData icon, String label, bool active,
      VoidCallback onTap, {Color? activeColor}) {
    final fg = active ? (activeColor ?? C.red) : C.textDim;
    final bgColor = active
        ? (activeColor ?? C.red).withValues(alpha: 0.15)
        : C.white.withValues(alpha: 0.04);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: active
                    ? (activeColor ?? C.red).withValues(alpha: 0.4)
                    : C.border,
              ),
            ),
            child: Icon(icon, color: fg, size: 24),
          ),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(
                  color: active ? C.white : C.textDim,
                  fontSize: 10,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
