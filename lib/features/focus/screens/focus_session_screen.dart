import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';
import '../../device/widgets/device_hub_sheet.dart';

enum _SessionMode { focus, strict, meeting }

class FocusSessionScreen extends StatefulWidget {
  const FocusSessionScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends State<FocusSessionScreen> {
  static const Color _ink = Color(0xFF14161A);
  static const Color _bg = Color(0xFFF6F3EF);
  static const Color _lime = Color(0xFFD6E89F);

  _SessionMode _mode = _SessionMode.strict;
  bool _isRunning = false;
  bool _isBreak = false;
  bool _snoozeLocked = true;
  bool _customScheduleEnabled = true;
  int _dailyGoalHours = 6;
  double _sensitivity = 1; // 0 = Low, 1 = Medium, 2 = High
  bool _joinedGroup = false;
  Timer? _timer;

  int _totalSeconds = (3 * 3600) + (12 * 60) + 40;
  int _remainingSeconds = (3 * 3600) + (12 * 60) + 40;

  final List<({String name, String phone, bool allowed})> _emergencyContacts = [
    (name: 'Amma', phone: '+91 98765 43210', allowed: true),
    (name: 'Karthik (Team Lead)', phone: '+91 91234 56789', allowed: true),
    (name: 'Appa', phone: '+91 99887 76655', allowed: false),
  ];

  // Mode-aware app presets (#5, #7)
  final Map<_SessionMode, List<({String name, IconData icon, Color bg, Color fg, bool allowed})>>
      _modeApps = {
    _SessionMode.focus: [
      (name: 'GitHub', icon: Icons.code_rounded, bg: const Color(0xFF181A1F), fg: Colors.white, allowed: true),
      (name: 'Notes', icon: Icons.sticky_note_2_rounded, bg: const Color(0xFFFFF4CC), fg: const Color(0xFF8A6A00), allowed: true),
      (name: 'Docs', icon: Icons.description_rounded, bg: const Color(0xFFE3EEFD), fg: const Color(0xFF1A73E8), allowed: true),
      (name: 'Gmail', icon: Icons.mail_outline_rounded, bg: const Color(0xFFFDECE9), fg: const Color(0xFFC24332), allowed: false),
      (name: 'WhatsApp', icon: Icons.chat_rounded, bg: const Color(0xFFE5F6EC), fg: const Color(0xFF1B8A4B), allowed: false),
      (name: 'Instagram', icon: Icons.camera_alt_outlined, bg: const Color(0xFFFCE8EE), fg: const Color(0xFFC13584), allowed: false),
    ],
    _SessionMode.strict: [
      (name: 'GitHub', icon: Icons.code_rounded, bg: const Color(0xFF181A1F), fg: Colors.white, allowed: true),
      (name: 'Slack', icon: Icons.tag_rounded, bg: const Color(0xFFECE8F7), fg: const Color(0xFF4A154B), allowed: true),
      (name: 'Notes', icon: Icons.sticky_note_2_rounded, bg: const Color(0xFFFFF4CC), fg: const Color(0xFF8A6A00), allowed: true),
      (name: 'Docs', icon: Icons.description_rounded, bg: const Color(0xFFE3EEFD), fg: const Color(0xFF1A73E8), allowed: true),
      (name: 'WhatsApp', icon: Icons.chat_rounded, bg: const Color(0xFFE5F6EC), fg: const Color(0xFF1B8A4B), allowed: false),
      (name: 'Instagram', icon: Icons.camera_alt_outlined, bg: const Color(0xFFFCE8EE), fg: const Color(0xFFC13584), allowed: false),
    ],
    _SessionMode.meeting: [
      (name: 'Meet', icon: Icons.videocam_rounded, bg: const Color(0xFFE5F6EC), fg: const Color(0xFF1B8A4B), allowed: true),
      (name: 'WhatsApp', icon: Icons.chat_rounded, bg: const Color(0xFFE5F6EC), fg: const Color(0xFF1B8A4B), allowed: true),
      (name: 'Gmail', icon: Icons.mail_outline_rounded, bg: const Color(0xFFFDECE9), fg: const Color(0xFFC24332), allowed: true),
      (name: 'Docs', icon: Icons.description_rounded, bg: const Color(0xFFE3EEFD), fg: const Color(0xFF1A73E8), allowed: true),
      (name: 'YouTube', icon: Icons.play_circle_outline_rounded, bg: const Color(0xFFFDECE9), fg: const Color(0xFFBA4232), allowed: false),
      (name: 'Instagram', icon: Icons.camera_alt_outlined, bg: const Color(0xFFFCE8EE), fg: const Color(0xFFC13584), allowed: false),
    ],
  };

  static const _groupMembers = <({String initials, String name, String status, Color color, bool active})>[
    (initials: 'AR', name: 'Arjun R.', status: 'Focusing · 01:42', color: Color(0xFF4F5D75), active: true),
    (initials: 'SM', name: 'Sneha M.', status: 'Focusing · 01:18', color: Color(0xFF7B6B8A), active: true),
    (initials: 'VK', name: 'Vikram K.', status: 'On 5m Break', color: Color(0xFF8A6D62), active: false),
  ];

  final List<({
    String title,
    String mode,
    String studyDuration,
    String breakDuration,
    int pickups,
    bool completed,
  })> _history = [
    (
      title: 'DSA & Graphs',
      mode: 'Strict',
      studyDuration: '2h 15m',
      breakDuration: '15m',
      pickups: 1,
      completed: true,
    ),
    (
      title: 'Client Architecture Call',
      mode: 'Meeting',
      studyDuration: '48m',
      breakDuration: '5m',
      pickups: 0,
      completed: true,
    ),
    (
      title: 'Flutter UI Sprint',
      mode: 'Focus',
      studyDuration: '1h 10m',
      breakDuration: '10m',
      pickups: 4,
      completed: false,
    ),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<({String name, IconData icon, Color bg, Color fg, bool allowed})> get _currentApps =>
      _modeApps[_mode]!;

  String get _modeLabel {
    return switch (_mode) {
      _SessionMode.focus => 'Focus Mode',
      _SessionMode.strict => 'Strict Mode',
      _SessionMode.meeting => 'Meeting Mode',
    };
  }

  String get _modeTitle {
    return switch (_mode) {
      _SessionMode.focus => 'Deep Work Flow',
      _SessionMode.strict => 'DSA & Coding',
      _SessionMode.meeting => 'Client & Team Calls',
    };
  }

  String get _sensitivityLabel {
    if (_sensitivity < 0.5) return 'Low';
    if (_sensitivity < 1.5) return 'Medium';
    return 'High';
  }

  int get _emergencyAllowedCount =>
      _emergencyContacts.where((c) => c.allowed).length;

  String get _formattedTime {
    final h = (_remainingSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((_remainingSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  double get _progress {
    if (_totalSeconds == 0) return 0;
    if (!_isRunning && _remainingSeconds == _totalSeconds && !_isBreak) {
      return 0.72;
    }
    return (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          message,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _selectMode(_SessionMode mode) {
    _timer?.cancel();
    final defaultSeconds = switch (mode) {
      _SessionMode.focus => 50 * 60,
      _SessionMode.strict => (3 * 3600) + (12 * 60) + 40,
      _SessionMode.meeting => 45 * 60,
    };
    setState(() {
      _mode = mode;
      _isRunning = false;
      _isBreak = false;
      _totalSeconds = defaultSeconds;
      _remainingSeconds = defaultSeconds;
      _snoozeLocked = mode == _SessionMode.strict;
    });
  }

  void _toggleSession() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        if (_remainingSeconds <= 1) {
          _timer?.cancel();
          setState(() {
            _remainingSeconds = _totalSeconds;
            _isRunning = false;
            _isBreak = false;
          });
          _showSnack('Session complete! Great focus.');
        } else {
          setState(() => _remainingSeconds--);
        }
      });
    }
  }

  void _startBreak() {
    _timer?.cancel();
    setState(() {
      _isBreak = true;
      _totalSeconds = 5 * 60;
      _remainingSeconds = 5 * 60;
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds <= 1) {
        _timer?.cancel();
        _selectMode(_mode);
        _showSnack('Break finished — ready to resume!');
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stopSession() {
    _timer?.cancel();
    setState(() {
      _history.insert(
        0,
        (
          title: _modeTitle,
          mode: _mode == _SessionMode.strict
              ? 'Strict'
              : _mode == _SessionMode.meeting
                  ? 'Meeting'
                  : 'Focus',
          studyDuration: 'Ended early',
          breakDuration: _isBreak ? '5m' : '0m',
          pickups: 0,
          completed: false,
        ),
      );
      _isRunning = false;
      _isBreak = false;
      _remainingSeconds = _totalSeconds;
    });
    _showSnack('Session saved to history.');
  }

  void _showDurationSheet() {
    const presets = <({String label, int seconds})>[
      (label: '25 min', seconds: 25 * 60),
      (label: '1 hour', seconds: 60 * 60),
      (label: '2 hours', seconds: 2 * 3600),
      (label: '3 hr 12 min', seconds: (3 * 3600) + (12 * 60) + 40),
      (label: '4 hours (Max)', seconds: 4 * 3600),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sheetHandle(),
                const SizedBox(height: 18),
                Text(
                  'Focus Duration',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Strict Focus supports sessions up to 4 hours.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.8,
                    color: BuddyColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                ...presets.map(
                  (preset) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Material(
                      color: _totalSeconds == preset.seconds
                          ? _bg
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: _totalSeconds == preset.seconds
                              ? _ink
                              : BuddyColors.border,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () {
                          _timer?.cancel();
                          setState(() {
                            _isRunning = false;
                            _isBreak = false;
                            _totalSeconds = preset.seconds;
                            _remainingSeconds = preset.seconds;
                          });
                          Navigator.of(sheetContext).pop();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          child: Row(
                            children: [
                              Text(
                                preset.label,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                              const Spacer(),
                              if (_totalSeconds == preset.seconds)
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAllowedAppsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final apps = _currentApps;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sheetHandle(),
                    const SizedBox(height: 18),
                    Text(
                      '$_modeLabel · App Rules',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Toggle which apps stay allowed in this mode.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.6,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(apps.length, (i) {
                      final app = apps[i];
                      return SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        secondary: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: app.bg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(app.icon, size: 18, color: app.fg),
                        ),
                        title: Text(
                          app.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        subtitle: Text(
                          app.allowed ? 'Allowed' : 'Restricted',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.8,
                            color: app.allowed
                                ? BuddyColors.success
                                : const Color(0xFFBA4232),
                          ),
                        ),
                        value: app.allowed,
                        activeTrackColor: _ink,
                        onChanged: (value) {
                          setState(() {
                            apps[i] = (
                              name: app.name,
                              icon: app.icon,
                              bg: app.bg,
                              fg: app.fg,
                              allowed: value,
                            );
                          });
                          setSheetState(() {});
                        },
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEmergencySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sheetHandle(),
                    const SizedBox(height: 18),
                    Text(
                      'Emergency Call Bypass',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Selected contacts can always reach you during Strict Focus.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.6,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(_emergencyContacts.length, (i) {
                      final contact = _emergencyContacts[i];
                      return SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          contact.name,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        subtitle: Text(
                          contact.phone,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: BuddyColors.textSecondary,
                          ),
                        ),
                        value: contact.allowed,
                        activeTrackColor: _ink,
                        onChanged: (value) {
                          setState(() {
                            _emergencyContacts[i] = (
                              name: contact.name,
                              phone: contact.phone,
                              allowed: value,
                            );
                          });
                          setSheetState(() {});
                        },
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetHandle() {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        decoration: BoxDecoration(
          color: BuddyColors.borderStrong,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allowedApps = _currentApps.where((a) => a.allowed).take(4).toList();

    return Stack(
      children: [
        // Matching soft lavender -> peach -> off-white top glow
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 290,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFEEE2F7),
                  Color(0xFFFAE8DF),
                  Color(0xFFF6F3EF),
                ],
                stops: [0.0, 0.52, 1.0],
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
            children: [
              // Top bar: Back + Focus Session title + live sync dot + Timer button
              Row(
                children: [
                  Material(
                    color: Colors.white.withValues(alpha: 0.90),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: widget.onBack ??
                          () => Navigator.of(context).maybePop(),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: _ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Focus Session',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 6.5,
                              height: 6.5,
                              decoration: const BoxDecoration(
                                color: BuddyColors.success,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'ESP32 Live Nudge Sync',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: BuddyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.white.withValues(alpha: 0.90),
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _showDurationSheet,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(
                          Icons.timer_outlined,
                          size: 20,
                          color: _ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Mode Switcher Pills (#2, #3, #5)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Row(
                  children: [
                    _ModeTab(
                      label: 'Focus',
                      selected: _mode == _SessionMode.focus,
                      onTap: () => _selectMode(_SessionMode.focus),
                    ),
                    _ModeTab(
                      label: 'Strict',
                      selected: _mode == _SessionMode.strict,
                      onTap: () => _selectMode(_SessionMode.strict),
                    ),
                    _ModeTab(
                      label: 'Meeting',
                      selected: _mode == _SessionMode.meeting,
                      onTap: () => _selectMode(_SessionMode.meeting),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Main Timer White Card with Gradient Sweep Ring
              Container(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: 210,
                      height: 210,
                      child: CustomPaint(
                        painter: _SessionRingPainter(progress: _progress),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _formattedTime,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 33,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.1,
                                  color: _ink,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _isBreak
                                    ? '5m Recovery Break'
                                    : 'Focus Window · $_modeLabel',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.2,
                                  fontWeight: FontWeight.w500,
                                  color: BuddyColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Snooze Lock Active banner pill
                    GestureDetector(
                      onTap: () =>
                          setState(() => _snoozeLocked = !_snoozeLocked),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: _snoozeLocked
                              ? const Color(0xFFFDF0EE)
                              : const Color(0xFFF4F2EE),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _snoozeLocked
                                ? const Color(0xFFF4D5D0)
                                : BuddyColors.border,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _snoozeLocked
                                  ? Icons.lock_outline_rounded
                                  : Icons.lock_open_rounded,
                              size: 16,
                              color: _snoozeLocked
                                  ? const Color(0xFFBA4232)
                                  : BuddyColors.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _snoozeLocked
                                    ? 'Snooze Lock Active (Hardware Locked)'
                                    : 'Snooze Lock Paused',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.2,
                                  fontWeight: FontWeight.w600,
                                  color: _snoozeLocked
                                      ? const Color(0xFFBA4232)
                                      : BuddyColors.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Study Mode + Allowed Apps Card (#7)
              GestureDetector(
                onTap: _showAllowedAppsSheet,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFECE8E1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '$_modeLabel:',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: BuddyColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'Edit rules',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _modeTitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            'Allowed Apps:',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: BuddyColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          ...allowedApps.map(
                            (app) => Padding(
                              padding: const EdgeInsets.only(left: 7),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: app.bg,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Icon(
                                  app.icon,
                                  size: 16,
                                  color: app.fg,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Primary Start/Pause + Stop/Break Controls (#2)
              ElevatedButton(
                onPressed: _toggleSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _ink,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(double.infinity, 56),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  _isRunning ? 'Pause Focus Session' : 'Active Focus Session',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              if (_isRunning || _remainingSeconds != _totalSeconds) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _startBreak,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _ink,
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFECE8E1)),
                          minimumSize: const Size(double.infinity, 44),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.coffee_outlined, size: 17),
                        label: const Text('5m Break'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _stopSession,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFBA4232),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFF4D5D0)),
                          minimumSize: const Size(double.infinity, 44),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.stop_rounded, size: 18),
                        label: const Text('End Session'),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 10),

              // Emergency Call Bypass tappable (#3)
              Center(
                child: GestureDetector(
                  onTap: _showEmergencySheet,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: Text(
                      'Emergency Call Bypass ($_emergencyAllowedCount Contacts Allowed)',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w600,
                        color: BuddyColors.textSecondary,
                        decoration: TextDecoration.underline,
                        decorationColor: BuddyColors.borderStrong,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Hardware Status Card -> opens Device Hub sheet
              Material(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Color(0xFFECE8E1)),
                ),
                child: InkWell(
                  onTap: () => DeviceHubSheet.show(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: BuddyColors.success.withValues(alpha: 0.10),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.sensors_rounded,
                            size: 20,
                            color: BuddyColors.success,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ESP32 Device',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _ink,
                                ),
                              ),
                              Text(
                                'Silent LED Soft Glow · Muted',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: BuddyColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: BuddyColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // Focus Settings Card (#2, #3)
              Text(
                'Focus Settings',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Daily goal selector
                    Row(
                      children: [
                        Text(
                          'Daily Goal',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.8,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        const Spacer(),
                        ...[4, 6, 8].map((hrs) {
                          final selected = _dailyGoalHours == hrs;
                          return Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _dailyGoalHours = hrs),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: selected ? _lime : _bg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  '${hrs}h',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: _ink,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Distraction sensitivity slider
                    Row(
                      children: [
                        Text(
                          'Distraction Sensitivity',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.8,
                            fontWeight: FontWeight.w600,
                            color: _ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _sensitivityLabel,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.2,
                            fontWeight: FontWeight.w700,
                            color: BuddyColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: _ink,
                        inactiveTrackColor: const Color(0xFFEBE7DF),
                        thumbColor: _ink,
                        overlayColor: _ink.withValues(alpha: 0.08),
                      ),
                      child: Slider(
                        value: _sensitivity,
                        min: 0,
                        max: 2,
                        divisions: 2,
                        onChanged: (value) =>
                            setState(() => _sensitivity = value),
                      ),
                    ),
                    const Divider(height: 18, color: Color(0xFFECE8E1)),
                    // Custom schedule row
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Custom Strict Schedule',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.8,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                              Text(
                                'Mon–Fri · 9:00 AM – 1:00 PM',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: BuddyColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _customScheduleEnabled,
                          activeTrackColor: _ink,
                          onChanged: (value) =>
                              setState(() => _customScheduleEnabled = value),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Group Focus Mode Card (#20)
              Text(
                'Group Focus Mode',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DSA Builders Room',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: _ink,
                                ),
                              ),
                              Text(
                                'Shared timer · 01:42:10 live',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: BuddyColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            setState(() => _joinedGroup = !_joinedGroup);
                            _showSnack(
                              _joinedGroup
                                  ? 'Joined DSA Builders focus room.'
                                  : 'Left focus room.',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _joinedGroup ? _lime : _ink,
                            foregroundColor: _joinedGroup ? _ink : Colors.white,
                            elevation: 0,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 9,
                            ),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            _joinedGroup ? 'Joined' : 'Join',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.2,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ..._groupMembers.map(
                      (member) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: member.color,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                member.initials,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                member.name,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: member.active
                                    ? const Color(0xFFEBF5EE)
                                    : const Color(0xFFF6F3EF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                member.status,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: member.active
                                      ? const Color(0xFF216E3F)
                                      : BuddyColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Session History Section (#15)
              Text(
                'Session History',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              ..._history.take(4).map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFECE8E1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14.2,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 3.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: item.completed
                                        ? const Color(0xFFEBF5EE)
                                        : const Color(0xFFFDF0EE),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    item.completed ? 'Completed' : 'Stopped',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.8,
                                      fontWeight: FontWeight.w600,
                                      color: item.completed
                                          ? const Color(0xFF216E3F)
                                          : const Color(0xFFBA4232),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                _HistoryStat(
                                  icon: Icons.timer_outlined,
                                  text: 'Study ${item.studyDuration}',
                                ),
                                _HistoryStat(
                                  icon: Icons.coffee_outlined,
                                  text: 'Break ${item.breakDuration}',
                                ),
                                _HistoryStat(
                                  icon: Icons.touch_app_outlined,
                                  text: '${item.pickups} pickups',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF14161A) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.8,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : BuddyColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryStat extends StatelessWidget {
  const _HistoryStat({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: BuddyColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.8,
            color: BuddyColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _SessionRingPainter extends CustomPainter {
  const _SessionRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = const Color(0xFFEBE8E3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    final sweepPaint = Paint()
      ..shader = const SweepGradient(
        colors: [
          Color(0xFFD6E89F),
          Color(0xFFF6D2B8),
          Color(0xFFD6C4F3),
          Color(0xFFD6E89F),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(startAngle);
    canvas.translate(-center.dx, -center.dy);
    canvas.drawArc(rect, 0, sweepAngle, false, sweepPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SessionRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
