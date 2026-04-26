import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'base_widget_card.dart';

class DeviceInfoWidget extends StatefulWidget {
  const DeviceInfoWidget({super.key});

  @override
  State<DeviceInfoWidget> createState() => _DeviceInfoWidgetState();
}

class _DeviceInfoWidgetState extends State<DeviceInfoWidget> {
  Map<String, String> _info = {};

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final plugin = DeviceInfoPlugin();
    final info = <String, String>{};
    try {
      if (Platform.isAndroid) {
        final d = await plugin.androidInfo;
        info['Device'] = '${d.manufacturer} ${d.model}';
        info['Android'] = d.version.release;
        info['SDK Level'] = d.version.sdkInt.toString();
        info['Build'] = d.display;
        info['Hardware'] = d.hardware;
        info['Security Patch'] = d.version.securityPatch ?? 'N/A';
      } else if (Platform.isIOS) {
        final d = await plugin.iosInfo;
        info['Device'] = d.name;
        info['Model'] = d.model;
        info['iOS'] = d.systemVersion;
        info['Identifier'] = d.identifierForVendor ?? 'N/A';
      }
    } catch (_) {}
    if (mounted) setState(() => _info = info);
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidgetCard(
      accentColor: const Color(0xFF7E57C2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF7E57C2).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.smartphone_rounded,
                  color: Color(0xFF7E57C2),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Device Info',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_info.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white.withValues(alpha: 0.4),
                  ),
                ),
              ),
            )
          else
            ..._info.entries.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.key,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.end,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
