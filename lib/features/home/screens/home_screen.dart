import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';
import '../../device/widgets/device_hub_sheet.dart';

enum _FocusFilter { all, study, coding, strict, meeting }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _ink = Color(0xFF14161A);
  static const Color _darkCard = Color(0xFF1C1E22);
  static const Color _lime = Color(0xFFD6E89F);

  _FocusFilter _selectedFilter = _FocusFilter.all;
  bool _snoozeLockOn = true;
  bool _timerRunning = false;
  bool _isFindingPhone = false;
  bool _isPlayingNote = false;
  Timer? _timer;
  int _elapsedSeconds = (5 * 3600) + (12 * 60) + 40; // 05:12:40

  final List<({String title, String time, bool done})> _tasks = [
    (title: 'Finalize onboarding UI flow', time: 'Today · 5:00 PM', done: true),
    (title: 'Review Q1 product roadmap', time: 'Today · 6:30 PM', done: false),
    (title: 'Prepare design demo deck', time: 'Tomorrow · 10:00 AM', done: false),
  ];

  final List<({
    String app,
    String sender,
    String preview,
    String draft,
  })> _pendingReplies = [
    (
      app: 'WhatsApp',
      sender: 'Arjun',
      preview: 'Can we move the review to 4 PM?',
      draft: "In a focus session right now — 4 PM works great, I'll confirm shortly.",
    ),
    (
      app: 'Gmail',
      sender: 'Design Team',
      preview: 'Final mockups ready for sign-off',
      draft: 'Thanks! Reviewing after my deep work block and will share notes today.',
    ),
  ];

  static const _weeklyHours = <({String day, double hours, bool today})>[
    (day: 'M', hours: 4.2, today: false),
    (day: 'T', hours: 3.6, today: false),
    (day: 'W', hours: 5.1, today: false),
    (day: 'T', hours: 3.9, today: false),
    (day: 'F', hours: 4.8, today: false),
    (day: 'S', hours: 1.6, today: false),
    (day: 'S', hours: 5.2, today: true),
  ];

  static const _sessions = <({
    _FocusFilter category,
    String title,
    String time,
    String lockLabel,
    int extraMembers,
  })>[
    (
      category: _FocusFilter.study,
      title: 'DSA & System Design',
      time: '10:30 AM – 02:30 PM',
      lockLabel: 'Snooze Lock ON',
      extraMembers: 4,
    ),
    (
      category: _FocusFilter.coding,
      title: 'Nexa Buddy UI Sprint',
      time: '03:00 PM – 05:00 PM',
      lockLabel: 'Strict Focus ON',
      extraMembers: 2,
    ),
    (
      category: _FocusFilter.meeting,
      title: 'Product Sync & Review',
      time: '05:30 PM – 06:15 PM',
      lockLabel: 'Auto-Shield ON',
      extraMembers: 6,
    ),
  ];

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedElapsed {
    final h = (_elapsedSeconds ~/ 3600).toString().padLeft(2, '0');
    final m = ((_elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() => _timerRunning = false);
    } else {
      setState(() => _timerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _elapsedSeconds++);
      });
    }
  }

  List<({
    _FocusFilter category,
    String title,
    String time,
    String lockLabel,
    int extraMembers,
  })> get _visibleSessions {
    if (_selectedFilter == _FocusFilter.all ||
        _selectedFilter == _FocusFilter.strict) {
      return _sessions;
    }
    final filtered =
        _sessions.where((s) => s.category == _selectedFilter).toList();
    return filtered.isEmpty ? [_sessions.first] : filtered;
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

  void _toggleFindPhone() {
    setState(() => _isFindingPhone = !_isFindingPhone);
    _showSnack(
      _isFindingPhone
          ? 'Ringing nearby connected phone...'
          : 'Find My Phone sound stopped.',
    );
  }

  void _toggleTask(int index) {
    final t = _tasks[index];
    setState(() {
      _tasks[index] = (title: t.title, time: t.time, done: !t.done);
    });
  }

  void _showAddTaskSheet() {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 22,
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
                  'New Task',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'e.g. Finish presentation slides',
                    filled: true,
                    fillColor: const Color(0xFFF6F3EF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      setState(() {
                        _tasks.insert(
                          0,
                          (title: text, time: 'Today · Synced', done: false),
                        );
                      });
                    }
                    Navigator.of(sheetContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Add Task'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showRepliesSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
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
                      'AI Suggested Replies',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (_pendingReplies.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Center(
                          child: Text(
                            'All caught up — no pending replies.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              color: BuddyColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      ...List.generate(_pendingReplies.length, (i) {
                        final item = _pendingReplies[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF6F3EF),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: const Color(0xFFEBE7DF),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '${item.app} · ${item.sender}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: _ink,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '"${item.preview}"',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.2,
                                    color: BuddyColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    item.draft,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12.6,
                                      color: _ink,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {
                                          setState(
                                            () => _pendingReplies.removeAt(i),
                                          );
                                          setSheetState(() {});
                                          _showSnack('Draft dismissed.');
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: _ink,
                                          minimumSize:
                                              const Size(double.infinity, 40),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text('Reject'),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          setState(
                                            () => _pendingReplies.removeAt(i),
                                          );
                                          setSheetState(() {});
                                          _showSnack(
                                            'Reply sent via ${item.app}.',
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _ink,
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          minimumSize:
                                              const Size(double.infinity, 40),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                        ),
                                        child: const Text('Approve & Send'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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

  void _showNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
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
                  'Notifications',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 14),
                const _NotifRow(
                  icon: Icons.bluetooth_connected_rounded,
                  title: 'Nexa Buddy V3.0 connected',
                  time: 'Just now',
                ),
                const SizedBox(height: 10),
                const _NotifRow(
                  icon: Icons.shield_outlined,
                  title: 'Auto-Shield muted 14 alerts during focus',
                  time: '18m ago',
                ),
                const SizedBox(height: 10),
                const _NotifRow(
                  icon: Icons.calendar_today_rounded,
                  title: 'Product Sync starts at 5:30 PM',
                  time: '1h ago',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessions = _visibleSessions;

    return Stack(
      children: [
        // Dreamy pastel lavender -> peach -> soft off-white ambient top glow
        const Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 310,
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
        Positioned(
          top: -40,
          right: -30,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFF9D7C2).withValues(alpha: 0.65),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Scrollable Home content
        SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 118),
            children: [
              // Top bar: Avatar + Greeting + BLE Device Pill + Notification Bell
              Row(
                children: [
                  // User Avatar
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF1F2229),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.9),
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      'PK',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good Focus',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: _ink,
                          ),
                        ),
                        Text(
                          'Pradeep Kumar',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.8,
                            fontWeight: FontWeight.w500,
                            color: BuddyColors.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Frosted BLE Connected Pill -> opens Device Hub sheet
                  GestureDetector(
                    onTap: () => DeviceHubSheet.show(context),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.66),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bluetooth_rounded,
                                size: 14,
                                color: _ink,
                              ),
                              const SizedBox(width: 5),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Nexa Buddy',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10.2,
                                      fontWeight: FontWeight.w700,
                                      color: _ink,
                                      height: 1.1,
                                    ),
                                  ),
                                  Text(
                                    'BLE Connected',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 9.2,
                                      fontWeight: FontWeight.w500,
                                      color: BuddyColors.success,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Notification Bell button
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _showNotificationsSheet,
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(
                              Icons.notifications_none_rounded,
                              size: 21,
                              color: _ink,
                            ),
                            Positioned(
                              top: 11,
                              right: 11,
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE05A47),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Bold Editorial Greeting
              Text(
                "Let's Make\nFocus Unbreakable",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  height: 1.14,
                  letterSpacing: -1.0,
                  color: _ink,
                ),
              ),

              const SizedBox(height: 22),

              // Signature Dark Today's Progress Card with Gradient Ring
              Container(
                padding: const EdgeInsets.fromLTRB(20, 18, 18, 22),
                decoration: BoxDecoration(
                  color: _darkCard,
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF282B31),
                      Color(0xFF1A1C20),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Today's Progress",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _toggleTimer,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _timerRunning
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 14,
                                  color: _lime,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _timerRunning ? 'Pause' : 'Live',
                                  style: GoogleFonts.plusJakartaSans(
                                    color: Colors.white.withValues(alpha: 0.88),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        // Gradient Sweep Progress Ring
                        GestureDetector(
                          onTap: _toggleTimer,
                          child: SizedBox(
                            width: 142,
                            height: 142,
                            child: CustomPaint(
                              painter: const _GradientRingPainter(
                                progress: 0.78,
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '78%',
                                      style: GoogleFonts.plusJakartaSans(
                                        color: Colors.white,
                                        fontSize: 27,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.8,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _formattedElapsed,
                                      style: GoogleFonts.plusJakartaSans(
                                        color:
                                            Colors.white.withValues(alpha: 0.85),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Deep Focus (6h)',
                                      style: GoogleFonts.plusJakartaSans(
                                        color:
                                            Colors.white.withValues(alpha: 0.50),
                                        fontSize: 10.2,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Vertical Divider
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 18),
                          width: 1,
                          height: 116,
                          color: Colors.white.withValues(alpha: 0.12),
                        ),

                        // Right Metric Column
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _DarkStatRow(
                                icon: Icons.assignment_outlined,
                                value: '3',
                                label: 'Task Sessions',
                              ),
                              SizedBox(height: 14),
                              _DarkStatRow(
                                icon: Icons.bolt_rounded,
                                value: '2',
                                label: 'Active Focus',
                              ),
                              SizedBox(height: 14),
                              _DarkStatRow(
                                icon: Icons.shield_outlined,
                                value: '1',
                                label: 'Shielded Slot',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Focus Modes Section
              Text(
                'Focus Modes',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipPill(
                      label: 'All',
                      selected: _selectedFilter == _FocusFilter.all,
                      onTap: () =>
                          setState(() => _selectedFilter = _FocusFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Study',
                      icon: Icons.menu_book_rounded,
                      selected: _selectedFilter == _FocusFilter.study,
                      onTap: () =>
                          setState(() => _selectedFilter = _FocusFilter.study),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Coding',
                      icon: Icons.code_rounded,
                      selected: _selectedFilter == _FocusFilter.coding,
                      onTap: () =>
                          setState(() => _selectedFilter = _FocusFilter.coding),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Strict',
                      icon: Icons.shield_outlined,
                      selected: _selectedFilter == _FocusFilter.strict,
                      onTap: () =>
                          setState(() => _selectedFilter = _FocusFilter.strict),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipPill(
                      label: 'Meeting',
                      icon: Icons.groups_outlined,
                      selected: _selectedFilter == _FocusFilter.meeting,
                      onTap: () => setState(
                        () => _selectedFilter = _FocusFilter.meeting,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Active Session Card(s)
              ...sessions.map(
                (session) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFECE8E1),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.025),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Snooze Lock ON soft coral pill
                            GestureDetector(
                              onTap: () => setState(
                                () => _snoozeLockOn = !_snoozeLockOn,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: _snoozeLockOn
                                      ? const Color(0xFFFDECE9)
                                      : const Color(0xFFF1EFEA),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6.5,
                                      height: 6.5,
                                      decoration: BoxDecoration(
                                        color: _snoozeLockOn
                                            ? const Color(0xFFE05A47)
                                            : BuddyColors.textMuted,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _snoozeLockOn
                                          ? session.lockLabel
                                          : 'Lock Paused',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: _snoozeLockOn
                                            ? const Color(0xFFC24332)
                                            : BuddyColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              width: 34,
                              height: 34,
                              decoration: const BoxDecoration(
                                color: Color(0xFFF5F3EF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.north_east_rounded,
                                size: 17,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          session.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.35,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 16,
                              color: BuddyColors.textSecondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              session.time,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.8,
                                fontWeight: FontWeight.w500,
                                color: BuddyColors.textSecondary,
                              ),
                            ),
                            const Spacer(),
                            _AvatarStack(extraCount: session.extraMembers),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // 5. Quick Actions Row
              Text(
                'Quick Actions',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.lock_clock_outlined,
                      label: 'Strict\nFocus',
                      onTap: () {
                        setState(() => _selectedFilter = _FocusFilter.strict);
                        _showSnack('Strict Focus mode ready.');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionTile(
                      icon: _isFindingPhone
                          ? Icons.notifications_active_rounded
                          : Icons.phonelink_ring_rounded,
                      label: _isFindingPhone ? 'Stop\nRing' : 'Find\nPhone',
                      highlighted: _isFindingPhone,
                      onTap: _toggleFindPhone,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionTile(
                      icon: _isPlayingNote
                          ? Icons.pause_circle_outline_rounded
                          : Icons.graphic_eq_rounded,
                      label: _isPlayingNote ? 'Pause\nNote' : 'Latest\nAudio',
                      onTap: () =>
                          setState(() => _isPlayingNote = !_isPlayingNote),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 6. AI Replies Waiting Card (#8, #9, #19)
              GestureDetector(
                onTap: _showRepliesSheet,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFECE8E1)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _pendingReplies.isEmpty
                              ? const Color(0xFFF5F3EF)
                              : _lime,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          size: 20,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _pendingReplies.isEmpty
                                  ? 'AI Replies Clear'
                                  : '${_pendingReplies.length} replies waiting approval',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _pendingReplies.isEmpty
                                  ? 'All WhatsApp & email drafts handled'
                                  : 'WhatsApp & Gmail drafts ready to review',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.2,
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

              const SizedBox(height: 22),

              // 7. Today's Tasks (Max 3 visible + Add button) (#13)
              Row(
                children: [
                  Text(
                    "Today's Tasks",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.35,
                      color: _ink,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _showAddTaskSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFEBE7DF)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_rounded, size: 15, color: _ink),
                          const SizedBox(width: 3),
                          Text(
                            'Add',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Column(
                  children: List.generate(
                    math.min(_tasks.length, 3),
                    (i) {
                      final task = _tasks[i];
                      final isLast = i == math.min(_tasks.length, 3) - 1;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => _toggleTask(i),
                            borderRadius: BorderRadius.vertical(
                              top: i == 0
                                  ? const Radius.circular(22)
                                  : Radius.zero,
                              bottom: isLast
                                  ? const Radius.circular(22)
                                  : Radius.zero,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 13,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: task.done
                                          ? _ink
                                          : Colors.transparent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: task.done
                                            ? _ink
                                            : BuddyColors.borderStrong,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: task.done
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          task.title,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13.6,
                                            fontWeight: FontWeight.w600,
                                            color: task.done
                                                ? BuddyColors.textMuted
                                                : _ink,
                                            decoration: task.done
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                        ),
                                        Text(
                                          task.time,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11.6,
                                            color: BuddyColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (!isLast)
                            const Divider(
                              height: 1,
                              indent: 50,
                              endIndent: 16,
                              color: Color(0xFFECE8E1),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 22),

              // 8. Latest Meeting Note Card (#16, #17)
              Text(
                'Latest Meeting Note',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.35,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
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
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: _ink,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: () => setState(
                              () => _isPlayingNote = !_isPlayingNote,
                            ),
                            icon: Icon(
                              _isPlayingNote
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Product Sync Recording',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: _ink,
                                ),
                              ),
                              Text(
                                _isPlayingNote
                                    ? 'Playing · 00:42 / 24:18'
                                    : 'Synced from Buddy · 24m',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: BuddyColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F3EF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'AI Summary',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: _ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Finalized onboarding UI flow and Wi-Fi setup inside Device Hub. 3 action items extracted.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.8,
                        height: 1.45,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // 9. Mini Weekly Focus Trend Card (#14, #15)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFECE8E1)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Weekly Focus',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            Text(
                              '28.4 hrs total this week',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: BuddyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F7E4),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '+14%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF3E5F1A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 86,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _weeklyHours.map((entry) {
                          final h = (entry.hours / 5.5) * 60;
                          return Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  width: 22,
                                  height: h,
                                  decoration: BoxDecoration(
                                    color: entry.today
                                        ? _lime
                                        : const Color(0xFFEBE7DF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  entry.day,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: entry.today
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: entry.today
                                        ? _ink
                                        : BuddyColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? const Color(0xFF14161A) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: highlighted
              ? const Color(0xFF14161A)
              : const Color(0xFFECE8E1),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: highlighted
                      ? Colors.white.withValues(alpha: 0.14)
                      : const Color(0xFFF6F3EF),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: highlighted ? Colors.white : const Color(0xFF14161A),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                  color: highlighted ? Colors.white : const Color(0xFF14161A),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientRingPainter extends CustomPainter {
  const _GradientRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 11.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track ring
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, trackPaint);

    // Soft pastel lime -> peach -> lavender sweep arc
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    final sweepPaint = Paint()
      ..shader = const SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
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
  bool shouldRepaint(covariant _GradientRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _DarkStatRow extends StatelessWidget {
  const _DarkStatRow({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 15,
            color: Colors.white.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white.withValues(alpha: 0.56),
                  fontSize: 10.6,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: icon == null ? 20 : 16,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: selected ? _HomeScreenState._lime : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? const Color(0xFFC9DC92)
                : const Color(0xFFEBE7DF),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: const Color(0xFF14161A),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: const Color(0xFF14161A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.extraCount});

  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 30,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: _miniAvatar('AR', const Color(0xFF4F5D75)),
          ),
          Positioned(
            left: 20,
            child: _miniAvatar('SM', const Color(0xFF7B6B8A)),
          ),
          Positioned(
            left: 40,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFF14161A),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                '+$extraCount',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniAvatar(String initials, Color bg) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  const _NotifRow({
    required this.icon,
    required this.title,
    required this.time,
  });

  final IconData icon;
  final String title;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8F4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BuddyColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: const Color(0xFF14161A)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.2,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF14161A),
              ),
            ),
          ),
          Text(
            time,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11.5,
              color: BuddyColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
