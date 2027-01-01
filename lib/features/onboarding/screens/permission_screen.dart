import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';
import '../../shell/main_shell.dart';

enum _PermissionState { pending, allowed, denied }

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  static const Color _ink = Color(0xFF111317);
  static const Color _whiteBg = Color(0xFFFAF8F4);

  _PermissionState _permissionState = _PermissionState.pending;

  void _onAllow() {
    setState(() => _permissionState = _PermissionState.allowed);
  }

  void _onDeny() {
    setState(() => _permissionState = _PermissionState.denied);
  }

  void _onReset() {
    setState(() => _permissionState = _PermissionState.pending);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _whiteBg,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 540;
            final stageWidth = isWide ? 460.0 : constraints.maxWidth;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Unified sunlit desk photo extending behind the rounded sheet corners
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: constraints.maxHeight * 0.76,
                  child: Center(
                    child: SizedBox(
                      width: stageWidth,
                      height: double.infinity,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            BuddyAssets.connectPortrait,
                            fit: BoxFit.cover,
                            alignment: const Alignment(0, 0.28),
                          ),
                          // Subtle top scrim for header legibility
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0x28FFFFFF),
                                  Color(0x00000000),
                                  Color(0x24000000),
                                ],
                                stops: [0.0, 0.45, 1.0],
                              ),
                            ),
                          ),
                          if (isWide) ...[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment(-0.88, 0),
                                  colors: [_whiteBg, Color(0x00FAF8F4)],
                                ),
                              ),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment(0.88, 0),
                                  end: Alignment.centerRight,
                                  colors: [Color(0x00FAF8F4), _whiteBg],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Top navigation bar matching Connect Device screen
                SafeArea(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: stageWidth,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
                        child: Row(
                          children: [
                            Material(
                              color: Colors.white.withValues(alpha: 0.84),
                              shape: const CircleBorder(
                                side: BorderSide(
                                  color: BuddyColors.border,
                                  width: 1,
                                ),
                              ),
                              child: InkWell(
                                onTap: () => Navigator.of(context).maybePop(),
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    size: 20,
                                    color: _ink,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                'Permissions Required',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  color: _ink,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.25,
                                ),
                              ),
                            ),
                            const SizedBox(width: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Crisp MNC-grade white permission bottom sheet
                Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: stageWidth,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(40),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 32,
                            offset: const Offset(0, -8),
                          ),
                        ],
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 10, 24, 18),
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            child: _buildSheetContent(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSheetContent() {
    switch (_permissionState) {
      case _PermissionState.pending:
        return Column(
          key: const ValueKey('pending'),
          mainAxisSize: MainAxisSize.min,
          children: [
            _sheetHandle(),
            const SizedBox(height: 14),
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _whiteBg,
                shape: BoxShape.circle,
                border: Border.all(color: BuddyColors.border, width: 1),
              ),
              child: const Icon(
                Icons.bluetooth_rounded,
                size: 22,
                color: _ink,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Enable Bluetooth',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.45,
                color: _ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Allow Bluetooth to discover Nexa Buddy, sync focus timers, and deliver live alerts.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.2,
                height: 1.42,
                color: BuddyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            // Subtle privacy assurance strip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: _whiteBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BuddyColors.border, width: 1),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: _ink,
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      'Only connects to your paired Nexa Buddy',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.8,
                        fontWeight: FontWeight.w600,
                        color: BuddyColors.textPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _onDeny,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: BuddyColors.borderStrong,
                        width: 1,
                      ),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Deny'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _onAllow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _ink,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Allow'),
                  ),
                ),
              ],
            ),
          ],
        );

      case _PermissionState.allowed:
        return Column(
          key: const ValueKey('allowed'),
          mainAxisSize: MainAxisSize.min,
          children: [
            _sheetHandle(),
            const SizedBox(height: 22),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: BuddyColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 30,
                color: BuddyColors.success,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Bluetooth Enabled!',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: _ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Your phone is ready to pair with Nexa Buddy. You can proceed to your Home Dashboard next.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.8,
                height: 1.48,
                color: BuddyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  PageRouteBuilder<void>(
                    transitionDuration: const Duration(milliseconds: 420),
                    pageBuilder: (_, animation, _) => const MainShell(),
                    transitionsBuilder: (_, animation, _, child) {
                      return FadeTransition(
                        opacity: CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        ),
                        child: child,
                      );
                    },
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
                elevation: 0,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Go to Home'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _onReset,
              child: Text(
                'Reset Permission Dialog',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: BuddyColors.textSecondary,
                ),
              ),
            ),
          ],
        );

      case _PermissionState.denied:
        return Column(
          key: const ValueKey('denied'),
          mainAxisSize: MainAxisSize.min,
          children: [
            _sheetHandle(),
            const SizedBox(height: 22),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: BuddyColors.warning.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bluetooth_disabled_rounded,
                size: 26,
                color: BuddyColors.warning,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Bluetooth Needed',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: _ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Without Bluetooth access, the app cannot locate nearby Nexa Buddy hardware or sync sessions.',
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.8,
                height: 1.48,
                color: BuddyColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      backgroundColor: Colors.white,
                      side: const BorderSide(
                        color: BuddyColors.borderStrong,
                        width: 1,
                      ),
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Go Back'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _onReset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _ink,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text('Try Again'),
                  ),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _sheetHandle() {
    return Container(
      width: 38,
      height: 4,
      decoration: BoxDecoration(
        color: BuddyColors.borderStrong,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
