import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/buddy_theme.dart';
import 'permission_screen.dart';

class ConnectDeviceScreen extends StatefulWidget {
  const ConnectDeviceScreen({super.key});

  @override
  State<ConnectDeviceScreen> createState() => _ConnectDeviceScreenState();
}

class _ConnectDeviceScreenState extends State<ConnectDeviceScreen>
    with SingleTickerProviderStateMixin {
  static const Color _ink = Color(0xFF111317);
  static const Color _whiteBg = Color(0xFFFAF8F4);

  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _openPermissionScreen() {
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, animation, _) => const PermissionScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _showQrScanSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),
                const SizedBox(height: 22),
                Container(
                  width: 196,
                  height: 196,
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const _CornerReticle(size: 132),
                      Icon(
                        Icons.qr_code_2_rounded,
                        size: 76,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                      Positioned(
                        bottom: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Camera Preview',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Scan QR on Buddy',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Align the QR code shown on your Nexa Buddy display inside the frame to pair instantly.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 13.5,
                      ),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    _openPermissionScreen();
                  },
                  child: const Text('Simulate Code Detected'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showHistorySheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _sheetHandle()),
                const SizedBox(height: 20),
                Text(
                  'Recent Devices',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _whiteBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: BuddyColors.border),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          BuddyAssets.connectPortrait,
                          width: 52,
                          height: 52,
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
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: _ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Warm Beige · Seen just now',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                color: BuddyColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _openPermissionScreen();
                        },
                        child: Text(
                          'Connect',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: _ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showHelpSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _sheetHandle()),
                const SizedBox(height: 20),
                Text(
                  'Pairing Tips',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 16),
                const _TipRow(
                  number: '1',
                  title: 'Keep Buddy powered on',
                  subtitle: 'Ensure your device is plugged in or charged.',
                ),
                const SizedBox(height: 12),
                const _TipRow(
                  number: '2',
                  title: 'Stay within 3 meters',
                  subtitle: 'Place your phone near your desk companion.',
                ),
                const SizedBox(height: 12),
                const _TipRow(
                  number: '3',
                  title: 'Turn on Bluetooth',
                  subtitle: 'Bluetooth is required for initial discovery.',
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Got it'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _sheetHandle() {
    return Container(
      width: 38,
      height: 4,
      decoration: BoxDecoration(
        color: BuddyColors.borderStrong,
        borderRadius: BorderRadius.circular(2),
      ),
    );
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
                // Full-screen seamless 9:16 bright Scandinavian desk photo
                Center(
                  child: SizedBox(
                    width: stageWidth,
                    height: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          BuddyAssets.connectPortrait,
                          fit: BoxFit.cover,
                          alignment: const Alignment(0, -0.02),
                        ),

                        // Refined concentric signal waves pulsing softly around Buddy
                        IgnorePointer(
                          child: AnimatedBuilder(
                            animation: _waveController,
                            builder: (context, _) {
                              return CustomPaint(
                                painter: _BuddySignalWavesPainter(
                                  progress: _waveController.value,
                                ),
                              );
                            },
                          ),
                        ),

                        // Very subtle bottom fade so buttons read cleanly on the oak desk
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(0, 0.42),
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x00FAF8F4),
                                Color(0x99FAF8F4),
                                Color(0xE6FAF8F4),
                              ],
                              stops: [0.0, 0.55, 1.0],
                            ),
                          ),
                        ),

                        // Soft side blends when viewed on a wide desktop screen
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

                // Pure minimal foreground chrome: Top bar + Bottom actions ONLY
                SafeArea(
                  child: Center(
                    child: SizedBox(
                      width: stageWidth,
                      height: double.infinity,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 10, 22, 20),
                        child: Column(
                          children: [
                            // Top navigation bar
                            Row(
                              children: [
                                _CircleIconButton(
                                  icon: Icons.arrow_back_rounded,
                                  tooltip: 'Back',
                                  onTap: () => Navigator.of(context).maybePop(),
                                ),
                                Expanded(
                                  child: Text(
                                    'Connect Device',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: _ink,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.25,
                                    ),
                                  ),
                                ),
                                _CircleIconButton(
                                  icon: Icons.schedule_rounded,
                                  tooltip: 'Recent devices',
                                  onTap: _showHistorySheet,
                                ),
                              ],
                            ),

                            const Spacer(),

                            // Primary action: Scan QR Code
                            ElevatedButton.icon(
                              onPressed: _showQrScanSheet,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _ink,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                minimumSize: const Size(double.infinity, 56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 20,
                              ),
                              label: const Text('Scan QR Code'),
                            ),

                            const SizedBox(height: 12),

                            // Secondary action: Connect Bluetooth
                            OutlinedButton.icon(
                              onPressed: _openPermissionScreen,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _ink,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.90),
                                side: const BorderSide(
                                  color: BuddyColors.borderStrong,
                                  width: 1,
                                ),
                                minimumSize: const Size(double.infinity, 56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(
                                Icons.bluetooth_rounded,
                                size: 20,
                              ),
                              label: const Text('Connect Bluetooth'),
                            ),

                            const SizedBox(height: 16),

                            // Help link
                            GestureDetector(
                              onTap: _showHelpSheet,
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                child: Text(
                                  'Having trouble pairing?',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: BuddyColors.textPrimary
                                        .withValues(alpha: 0.72),
                                    decoration: TextDecoration.underline,
                                    decorationColor: BuddyColors.borderStrong,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
}

/// Ultra-clean Apple/AirPods-style expanding signal rings centered on Buddy.
class _BuddySignalWavesPainter extends CustomPainter {
  const _BuddySignalWavesPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Centered right on Buddy's rounded head/visor inside the 9:16 portrait
    final center = Offset(size.width * 0.50, size.height * 0.53);
    final minRadius = size.width * 0.25;
    final maxExpand = size.width * 0.34;

    const ringCount = 3;
    for (var i = 0; i < ringCount; i++) {
      final t = (progress + (i / ringCount)) % 1.0;
      final eased = Curves.easeOut.transform(t);
      final radius = minRadius + (maxExpand * eased);
      // Smooth fade-in then graceful fade-out
      final fade = (t < 0.15 ? t / 0.15 : (1.0 - t) / 0.85).clamp(0.0, 1.0);

      // Soft translucent white halo stroke
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: fade * 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(center, radius, glowPaint);

      // Crisp ultra-thin charcoal hairline accent for bright-wall legibility
      final hairlinePaint = Paint()
        ..color = const Color(0xFF111317).withValues(alpha: fade * 0.11)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, radius, hairlinePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BuddySignalWavesPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.82),
      shape: const CircleBorder(
        side: BorderSide(color: BuddyColors.border, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: const Color(0xFF111317)),
          ),
        ),
      ),
    );
  }
}

class _CornerReticle extends StatelessWidget {
  const _CornerReticle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: const _ReticlePainter()),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  const _ReticlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const cornerLen = 22.0;
    const r = 10.0;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, cornerLen)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(cornerLen, 0)
      ..moveTo(size.width - cornerLen, 0)
      ..lineTo(size.width - r, 0)
      ..quadraticBezierTo(size.width, 0, size.width, r)
      ..lineTo(size.width, cornerLen)
      ..moveTo(size.width, size.height - cornerLen)
      ..lineTo(size.width, size.height - r)
      ..quadraticBezierTo(
          size.width, size.height, size.width - r, size.height)
      ..lineTo(size.width - cornerLen, size.height)
      ..moveTo(cornerLen, size.height)
      ..lineTo(r, size.height)
      ..quadraticBezierTo(0, size.height, 0, size.height - r)
      ..lineTo(0, size.height - cornerLen);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TipRow extends StatelessWidget {
  const _TipRow({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFFAF8F4),
            shape: BoxShape.circle,
            border: Border.all(color: BuddyColors.border),
          ),
          child: Text(
            number,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111317),
            ),
          ),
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
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  color: BuddyColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
