import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';

/// Clean MNC-styled Device Hub modal sheet opened from the top Nexa Buddy pill.
/// Covers Device Management (#22), Wi-Fi Config (#1), Find My Phone (#21), and OTA (#23).
class DeviceHubSheet extends StatefulWidget {
  const DeviceHubSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => const DeviceHubSheet(),
    );
  }

  @override
  State<DeviceHubSheet> createState() => _DeviceHubSheetState();
}

class _DeviceHubSheetState extends State<DeviceHubSheet> {
  static const Color _ink = Color(0xFF111317);
  static const Color _bg = Color(0xFFFAF8F4);

  String _connectedWifi = 'Not configured';
  bool _isRinging = false;
  bool _isCheckingUpdate = false;
  String _firmwareStatus = 'v3.0.4 · Up to date';

  void _openWifiSetup() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (sheetContext) => _WifiConfigSheet(
        currentNetwork: _connectedWifi,
        onConnected: (network) {
          setState(() => _connectedWifi = network);
        },
      ),
    );
  }

  void _toggleFindMyPhone() {
    setState(() => _isRinging = !_isRinging);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          _isRinging
              ? 'Ringing your connected phone...'
              : 'Find My Phone sound stopped.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _checkFirmware() async {
    if (_isCheckingUpdate) return;
    setState(() {
      _isCheckingUpdate = true;
      _firmwareStatus = 'Checking for updates...';
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _isCheckingUpdate = false;
      _firmwareStatus = 'v3.0.4 · Up to date';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: BuddyColors.borderStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),

            // Connected Device Header Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _bg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: BuddyColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      BuddyAssets.connectPortrait,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nexa Buddy V3.0',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: const BoxDecoration(
                                color: BuddyColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Connected · 94% battery',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: BuddyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Device Action Rows
            _HubActionTile(
              icon: Icons.wifi_rounded,
              title: 'Wi-Fi Network',
              subtitle: _connectedWifi == 'Not configured'
                  ? 'Tap to set up for audio sync & OTA'
                  : 'Connected to $_connectedWifi',
              trailing: Text(
                _connectedWifi == 'Not configured' ? 'Set up' : 'Change',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _ink,
                ),
              ),
              onTap: _openWifiSetup,
            ),
            const SizedBox(height: 10),
            _HubActionTile(
              icon: _isRinging
                  ? Icons.notifications_active_rounded
                  : Icons.phonelink_ring_rounded,
              title: 'Find My Phone',
              subtitle: _isRinging
                  ? 'Playing alert sound now'
                  : 'Ring nearby connected phone',
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _isRinging ? _ink : _bg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _isRinging ? _ink : BuddyColors.border,
                  ),
                ),
                child: Text(
                  _isRinging ? 'Stop' : 'Ring',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _isRinging ? Colors.white : _ink,
                  ),
                ),
              ),
              onTap: _toggleFindMyPhone,
            ),
            const SizedBox(height: 10),
            _HubActionTile(
              icon: Icons.system_update_rounded,
              title: 'Firmware Update',
              subtitle: _firmwareStatus,
              trailing: _isCheckingUpdate
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _ink,
                      ),
                    )
                  : const Icon(
                      Icons.chevron_right_rounded,
                      color: BuddyColors.textSecondary,
                    ),
              onTap: _checkFirmware,
            ),
            const SizedBox(height: 10),
            _HubActionTile(
              icon: Icons.shield_outlined,
              title: 'Permissions & Privacy',
              subtitle: 'Bluetooth active · Manage app access',
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: BuddyColors.textSecondary,
              ),
              onTap: () => Navigator.of(context).pop(),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB42318),
                  side: const BorderSide(color: Color(0xFFF0D3D0)),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text('Unpair Device'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubActionTile extends StatelessWidget {
  const _HubActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: BuddyColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8F4),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 19, color: const Color(0xFF111317)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF111317),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _WifiConfigSheet extends StatefulWidget {
  const _WifiConfigSheet({
    required this.currentNetwork,
    required this.onConnected,
  });

  final String currentNetwork;
  final ValueChanged<String> onConnected;

  @override
  State<_WifiConfigSheet> createState() => _WifiConfigSheetState();
}

class _WifiConfigSheetState extends State<_WifiConfigSheet> {
  static const Color _ink = Color(0xFF111317);
  static const _networks = <String>[
    'Studio_5G',
    'Home_Fiber_2.4G',
    'Workspace_Mesh',
  ];

  late String _selected = _networks.contains(widget.currentNetwork)
      ? widget.currentNetwork
      : _networks.first;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: BuddyColors.borderStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Connect Buddy to Wi-Fi',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enables fast meeting recording transfers and automatic firmware updates.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: BuddyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            ..._networks.map((name) {
              final selected = name == _selected;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: selected ? const Color(0xFFFAF8F4) : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: selected ? _ink : BuddyColors.border,
                      width: selected ? 1.3 : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: () => setState(() => _selected = name),
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.wifi_rounded,
                            size: 19,
                            color: selected ? _ink : BuddyColors.textSecondary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: _ink,
                              ),
                            ),
                          ),
                          if (selected)
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 19,
                              color: _ink,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                widget.onConnected(_selected);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Connect Network'),
            ),
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Skip for now',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w600,
                    color: BuddyColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
