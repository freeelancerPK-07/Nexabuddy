import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/buddy_theme.dart';
import '../ai_agent/screens/ai_agent_screen.dart';
import '../device/widgets/device_hub_sheet.dart';
import '../focus/screens/focus_session_screen.dart';
import '../home/screens/home_screen.dart';
import '../itinerary/screens/itinerary_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const Color _ink = Color(0xFF14161A);
  static const Color _bg = Color(0xFFF6F3EF);

  // Page indices: 0 = Home, 1 = Session, 2 = AI Agent (center), 3 = Itinerary
  int _index = 0;

  late final List<Widget> _pages = [
    const HomeScreen(),
    FocusSessionScreen(onBack: () => setState(() => _index = 0)),
    const AiAgentScreen(),
    ItineraryScreen(onBack: () => setState(() => _index = 0)),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _bg,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 540;
            final stageWidth = isWide ? 460.0 : constraints.maxWidth;

            return Center(
              child: SizedBox(
                width: stageWidth,
                height: double.infinity,
                child: Stack(
                  children: [
                    IndexedStack(
                      index: _index,
                      children: _pages,
                    ),

                    // Floating Notched White Bar + Center Matte-Black AI Agent FAB
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: bottomSafe + 12,
                      child: SizedBox(
                        height: 92,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.bottomCenter,
                          children: [
                            // Sculpted white notched pill surface
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              height: 68,
                              child: CustomPaint(
                                painter: const _NotchedBarPainter(),
                                child: Row(
                                  children: [
                                    // Left pair: Home & Session
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: Icons.home_outlined,
                                        activeIcon: Icons.home_rounded,
                                        label: 'Home',
                                        selected: _index == 0,
                                        onTap: () =>
                                            setState(() => _index = 0),
                                      ),
                                    ),
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: Icons.timer_outlined,
                                        activeIcon: Icons.timer_rounded,
                                        label: 'Session',
                                        selected: _index == 1,
                                        onTap: () =>
                                            setState(() => _index = 1),
                                      ),
                                    ),
                                    // Center cradle spacer for floating AI Agent button
                                    const SizedBox(width: 78),
                                    // Right pair: Itinerary & Device
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: Icons.calendar_today_outlined,
                                        activeIcon:
                                            Icons.calendar_today_rounded,
                                        label: 'Itinerary',
                                        selected: _index == 3,
                                        onTap: () =>
                                            setState(() => _index = 3),
                                      ),
                                    ),
                                    Expanded(
                                      child: _NavBarItem(
                                        icon: Icons.devices_other_outlined,
                                        activeIcon: Icons.devices_other_rounded,
                                        label: 'Device',
                                        selected: false,
                                        onTap: () =>
                                            DeviceHubSheet.show(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Elevated Center Matte-Black AI Agent Circle Button
                            Positioned(
                              top: 0,
                              child: GestureDetector(
                                onTap: () => setState(() => _index = 2),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeOutCubic,
                                  width: 58,
                                  height: 58,
                                  decoration: BoxDecoration(
                                    color: _ink,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _index == 2
                                          ? const Color(0xFFD6E89F)
                                          : Colors.white.withValues(
                                              alpha: 0.90,
                                            ),
                                      width: _index == 2 ? 2.5 : 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.22),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(11),
                                    child: Image.asset(
                                      BuddyAssets.logoMark,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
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
            );
          },
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const Color _ink = Color(0xFF14161A);
  static const Color _muted = Color(0xFF9A9EA6);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? activeIcon : icon,
            size: 22,
            color: selected ? _ink : _muted,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.6,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? _ink : _muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom-painted floating white pill with a smooth sculpted center U-notch
/// cradling the elevated AI Agent button.
class _NotchedBarPainter extends CustomPainter {
  const _NotchedBarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const r = 26.0;
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    const notchWidth = 104.0;
    const notchDepth = 39.0;

    final path = Path()
      ..moveTo(r, 0)
      ..lineTo(cx - notchWidth / 2, 0)
      ..cubicTo(
        cx - notchWidth * 0.28,
        0,
        cx - notchWidth * 0.26,
        notchDepth,
        cx,
        notchDepth,
      )
      ..cubicTo(
        cx + notchWidth * 0.26,
        notchDepth,
        cx + notchWidth * 0.28,
        0,
        cx + notchWidth / 2,
        0,
      )
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..close();

    // Soft floating elevation shadow matching the reference mockup
    canvas.drawShadow(
      path,
      Colors.black.withValues(alpha: 0.14),
      18,
      false,
    );

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Subtle crisp hairline rim
    final borderPaint = Paint()
      ..color = const Color(0xFFECE8E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
