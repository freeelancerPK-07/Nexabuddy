import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';

enum _ScheduleFilter { all, autoShield, calendar, strict }

class _ScheduleSlot {
  _ScheduleSlot({
    required this.time,
    required this.period,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.badgeBg,
    required this.badgeFg,
    required this.badgeIcon,
    required this.category,
    required this.extraMembers,
    required this.dayIndex,
  });

  final String time;
  final String period;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final Color badgeBg;
  final Color badgeFg;
  final IconData badgeIcon;
  final _ScheduleFilter category;
  final int extraMembers;
  final int dayIndex;
  bool shieldActive = true;
}

class ItineraryScreen extends StatefulWidget {
  const ItineraryScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ItineraryScreen> createState() => _ItineraryScreenState();
}

class _ItineraryScreenState extends State<ItineraryScreen> {
  static const Color _ink = Color(0xFF14161A);

  static const _days = <({String shortDay, String num, String fullDate})>[
    (shortDay: 'Mon', num: '21', fullDate: 'Mon, Dec 21'),
    (shortDay: 'Tue', num: '22', fullDate: 'Tue, Dec 22'),
    (shortDay: 'Wed', num: '23', fullDate: 'Wed, Dec 23'),
    (shortDay: 'Thu', num: '24', fullDate: 'Thu, Dec 24'),
    (shortDay: 'Fri', num: '25', fullDate: 'Fri, Dec 25'),
    (shortDay: 'Sat', num: '26', fullDate: 'Sat, Dec 26'),
  ];

  int _selectedDay = 1; // Tue, Dec 22
  _ScheduleFilter _filter = _ScheduleFilter.all;
  bool _isSyncing = false;

  late final List<_ScheduleSlot> _slots = [
    _ScheduleSlot(
      time: '9:00',
      period: 'AM',
      title: 'Mock Interview',
      subtitle: 'Client meeting, notifications muted',
      badgeLabel: 'Shield ON',
      badgeBg: const Color(0xFFEAF2FE),
      badgeFg: const Color(0xFF2B63B8),
      badgeIcon: Icons.shield_outlined,
      category: _ScheduleFilter.autoShield,
      extraMembers: 4,
      dayIndex: 1,
    ),
    _ScheduleSlot(
      time: '11:00',
      period: 'AM',
      title: 'Reels Guard Active',
      subtitle: 'DSA exam prep, strict browser block',
      badgeLabel: 'Strict Mode',
      badgeBg: const Color(0xFFF3ECFC),
      badgeFg: const Color(0xFF6B3FA0),
      badgeIcon: Icons.lock_outline_rounded,
      category: _ScheduleFilter.strict,
      extraMembers: 2,
      dayIndex: 1,
    ),
    _ScheduleSlot(
      time: '3:00',
      period: 'PM',
      title: 'Product Design Sync',
      subtitle: 'Synced from Google Calendar · Meet',
      badgeLabel: 'Calendar',
      badgeBg: const Color(0xFFEBF5EE),
      badgeFg: const Color(0xFF216E3F),
      badgeIcon: Icons.calendar_today_outlined,
      category: _ScheduleFilter.calendar,
      extraMembers: 5,
      dayIndex: 1,
    ),
    _ScheduleSlot(
      time: '10:00',
      period: 'AM',
      title: 'Deep Architecture Sprint',
      subtitle: 'Focus mode auto-restores after session',
      badgeLabel: 'Shield ON',
      badgeBg: const Color(0xFFEAF2FE),
      badgeFg: const Color(0xFF2B63B8),
      badgeIcon: Icons.shield_outlined,
      category: _ScheduleFilter.autoShield,
      extraMembers: 3,
      dayIndex: 0,
    ),
  ];

  List<_ScheduleSlot> get _visibleSlots {
    var list = _slots.where((s) => s.dayIndex == _selectedDay).toList();
    if (list.isEmpty) {
      list = _slots.take(2).toList();
    }
    if (_filter == _ScheduleFilter.all) return list;
    return list.where((s) => s.category == _filter).toList();
  }

  Future<void> _syncCalendar() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _ink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Text(
          'Calendar synced · Auto-Shield rules updated.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAddSlotSheet() {
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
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
                  'Add Focus Slot',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'e.g. System Design Revision',
                    filled: true,
                    fillColor: const Color(0xFFF6F3EF),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: noteCtrl,
                  decoration: InputDecoration(
                    hintText: 'Auto-Shield note (optional)',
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
                    final title = titleCtrl.text.trim();
                    if (title.isNotEmpty) {
                      setState(() {
                        _slots.insert(
                          0,
                          _ScheduleSlot(
                            time: '4:30',
                            period: 'PM',
                            title: title,
                            subtitle: noteCtrl.text.trim().isEmpty
                                ? 'Auto-Shield active, notifications muted'
                                : noteCtrl.text.trim(),
                            badgeLabel: 'Shield ON',
                            badgeBg: const Color(0xFFEAF2FE),
                            badgeFg: const Color(0xFF2B63B8),
                            badgeIcon: Icons.shield_outlined,
                            category: _ScheduleFilter.autoShield,
                            extraMembers: 1,
                            dayIndex: _selectedDay,
                          ),
                        );
                      });
                    }
                    Navigator.of(sheetContext).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 52),
                    shape: const StadiumBorder(),
                  ),
                  child: const Text('Save Focus Slot'),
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
    final visible = _visibleSlots;
    final currentDay = _days[_selectedDay];

    return Stack(
      children: [
        // Matching pastel lavender -> peach -> off-white top glow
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
              // Top Bar: Back + Date + Add Focus Slot pill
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
                    child: Text(
                      currentDay.fullDate,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: _ink,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAddSlotSheet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _ink,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 11,
                      ),
                      minimumSize: Size.zero,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 17),
                    label: Text(
                      'Add Focus Slot',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // Focus Schedule Heading + Calendar Sync Pill
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Focus\nSchedule',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 30,
                        fontWeight: FontWeight.w600,
                        height: 1.12,
                        letterSpacing: -1.0,
                        color: _ink,
                      ),
                    ),
                  ),
                  Material(
                    color: Colors.white,
                    shape: const StadiumBorder(
                      side: BorderSide(color: Color(0xFFECE8E1)),
                    ),
                    child: InkWell(
                      onTap: _syncCalendar,
                      customBorder: const StadiumBorder(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _isSyncing
                                ? const SizedBox(
                                    width: 15,
                                    height: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _ink,
                                    ),
                                  )
                                : const Icon(
                                    Icons.calendar_month_outlined,
                                    size: 16,
                                    color: _ink,
                                  ),
                            const SizedBox(width: 7),
                            Text(
                              _isSyncing ? 'Syncing...' : 'Calendar Sync',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.4,
                                fontWeight: FontWeight.w600,
                                color: _ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Horizontal Week Day Strip (White capsules, black active circle)
              SizedBox(
                height: 76,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(_days.length, (i) {
                    final day = _days[i];
                    final selected = i == _selectedDay;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedDay = i),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          margin: EdgeInsets.only(
                            right: i == _days.length - 1 ? 0 : 7,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFFE0DBD3)
                                  : const Color(0xFFF0ECE6),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                day.shortDay,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? _ink
                                      : BuddyColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? _ink
                                      : const Color(0xFFF6F4F0),
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  day.num,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? Colors.white
                                        : BuddyColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 18),

              // Filter Chips Row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ScheduleFilterChip(
                      label: 'All',
                      selected: _filter == _ScheduleFilter.all,
                      onTap: () =>
                          setState(() => _filter = _ScheduleFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _ScheduleFilterChip(
                      label: 'Auto-Shield',
                      icon: Icons.verified_user_outlined,
                      selected: _filter == _ScheduleFilter.autoShield,
                      onTap: () =>
                          setState(() => _filter = _ScheduleFilter.autoShield),
                    ),
                    const SizedBox(width: 8),
                    _ScheduleFilterChip(
                      label: 'Calendar',
                      icon: Icons.calendar_today_outlined,
                      selected: _filter == _ScheduleFilter.calendar,
                      onTap: () =>
                          setState(() => _filter = _ScheduleFilter.calendar),
                    ),
                    const SizedBox(width: 8),
                    _ScheduleFilterChip(
                      label: 'Strict',
                      icon: Icons.star_outline_rounded,
                      selected: _filter == _ScheduleFilter.strict,
                      onTap: () =>
                          setState(() => _filter = _ScheduleFilter.strict),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // Morning Section Heading
              Row(
                children: [
                  const Icon(
                    Icons.wb_sunny_outlined,
                    size: 18,
                    color: _ink,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Morning',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: _ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _selectedDay == 1 ? 'Today' : currentDay.shortDay,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: BuddyColors.textSecondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Timeline Schedule Cards
              if (visible.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 34),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFECE8E1)),
                  ),
                  child: Center(
                    child: Text(
                      'No slots in this filter yet.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                ...visible.map(
                  (slot) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TimelineSlotCard(
                      slot: slot,
                      onToggleShield: () {
                        setState(() => slot.shieldActive = !slot.shieldActive);
                      },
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

class _ScheduleFilterChip extends StatelessWidget {
  const _ScheduleFilterChip({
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
        padding: EdgeInsets.symmetric(
          horizontal: icon == null ? 20 : 15,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF14161A) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected
                ? const Color(0xFF14161A)
                : const Color(0xFFECE8E1),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 16,
                color: selected ? Colors.white : const Color(0xFF14161A),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF14161A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineSlotCard extends StatelessWidget {
  const _TimelineSlotCard({
    required this.slot,
    required this.onToggleShield,
  });

  final _ScheduleSlot slot;
  final VoidCallback onToggleShield;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFECE8E1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slot.time,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF14161A),
                    ),
                  ),
                  Text(
                    slot.period,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: BuddyColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Column(
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: const BoxDecoration(
                              color: BuddyColors.borderStrong,
                              shape: BoxShape.circle,
                            ),
                          ),
                          Expanded(
                            child: Container(
                              width: 1.2,
                              color: BuddyColors.border,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: BuddyColors.borderStrong,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          slot.title,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15.8,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: const Color(0xFF14161A),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Text(
                      slot.subtitle,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.2,
                        color: BuddyColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: onToggleShield,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: slot.shieldActive
                                  ? slot.badgeBg
                                  : const Color(0xFFF3F1ED),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  slot.badgeIcon,
                                  size: 13,
                                  color: slot.shieldActive
                                      ? slot.badgeFg
                                      : BuddyColors.textSecondary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  slot.shieldActive
                                      ? slot.badgeLabel
                                      : 'Paused',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.2,
                                    fontWeight: FontWeight.w600,
                                    color: slot.shieldActive
                                        ? slot.badgeFg
                                        : BuddyColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        _MiniAvatarStack(extraCount: slot.extraMembers),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAvatarStack extends StatelessWidget {
  const _MiniAvatarStack({required this.extraCount});

  final int extraCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 28,
      child: Stack(
        children: [
          Positioned(left: 0, child: _avatar('PK', const Color(0xFF4F5D75))),
          Positioned(left: 19, child: _avatar('AN', const Color(0xFF8A6D62))),
          Positioned(
            left: 38,
            child: Container(
              width: 28,
              height: 28,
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
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(String text, Color color) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
