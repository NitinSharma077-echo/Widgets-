import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'base_widget_card.dart';

class NetworkWidget extends StatefulWidget {
  const NetworkWidget({super.key});

  @override
  State<NetworkWidget> createState() => _NetworkWidgetState();
}

class _NetworkWidgetState extends State<NetworkWidget> {
  final _connectivity = Connectivity();
  final _netInfo = NetworkInfo();

  List<ConnectivityResult> _results = [ConnectivityResult.none];
  String? _ssid;
  String? _ip;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _refresh();
    _sub = _connectivity.onConnectivityChanged.listen((_) => _refresh());
  }

  Future<void> _refresh() async {
    final results = await _connectivity.checkConnectivity();
    String? ssid, ip;
    if (results.contains(ConnectivityResult.wifi)) {
      // Request location permission needed for WiFi SSID on Android 10+
      final status = await Permission.locationWhenInUse.request();
      if (status.isGranted) {
        try { ssid = (await _netInfo.getWifiName())?.replaceAll('"', ''); } catch (_) {}
      } else {
        ssid = 'Permission needed';
      }
      try { ip = await _netInfo.getWifiIP(); } catch (_) {}
    }
    if (mounted) setState(() { _results = results; _ssid = ssid; _ip = ip; });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  bool get _isWifi => _results.contains(ConnectivityResult.wifi);
  bool get _isMobile => _results.contains(ConnectivityResult.mobile);
  bool get _isConnected => _isWifi || _isMobile;

  @override
  Widget build(BuildContext context) {
    final accent = _isConnected ? const Color(0xFF4FC3F7) : Colors.grey;
    return BaseWidgetCard(
      accentColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _isWifi
                      ? Icons.wifi_rounded
                      : _isMobile
                          ? Icons.signal_cellular_alt_rounded
                          : Icons.wifi_off_rounded,
                  color: accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Network',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (_isConnected
                          ? const Color(0xFF66BB6A)
                          : const Color(0xFFEF5350))
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isConnected ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: _isConnected
                        ? const Color(0xFF66BB6A)
                        : const Color(0xFFEF5350),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _row(Icons.category_rounded, 'Type',
              _isWifi ? 'Wi-Fi' : _isMobile ? 'Mobile Data' : 'None'),
          if (_ssid != null) ...[
            const SizedBox(height: 10),
            _row(Icons.router_rounded, 'SSID', _ssid!),
          ],
          if (_ip != null) ...[
            const SizedBox(height: 10),
            _row(Icons.language_rounded, 'IP Address', _ip!),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white30, size: 15),
        const SizedBox(width: 8),
        Text(label,
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.45), fontSize: 12)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
