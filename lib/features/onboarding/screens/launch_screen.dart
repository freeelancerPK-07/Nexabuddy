import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../../../core/theme/buddy_theme.dart';
import 'connect_device_screen.dart';

class LaunchScreen extends StatefulWidget {
  const LaunchScreen({super.key});

  @override
  State<LaunchScreen> createState() => _LaunchScreenState();
}

class _LaunchScreenState extends State<LaunchScreen>
    with TickerProviderStateMixin {
  VideoPlayerController? _videoController;
  bool _videoReady = false;

  late final AnimationController _entryController;
  late final AnimationController _arrowController;

  late final Animation<double> _badgeFade;
  late final Animation<Offset> _badgeSlide;
  late final Animation<Offset> _waveSlide;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();

    _arrowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _badgeFade = CurvedAnimation(
      parent: _entryController,
      curve: const Interval(0.0, 0.42, curve: Curves.easeOutCubic),
    );
    _badgeSlide = Tween<Offset>(
      begin: const Offset(0, -0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutCubic),
      ),
    );

    _waveSlide = Tween<Offset>(
      begin: const Offset(0.28, 0.32),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entryController,
        curve: const Interval(0.45, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _initLaunchVideo();
  }

  Future<void> _initLaunchVideo() async {
    try {
      final controller = VideoPlayerController.asset(
        BuddyAssets.launchVideo,
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      _videoController = controller;

      await controller.initialize();
      await controller.setVolume(0.0); // Muted for instant autoplay on Web/iOS/Android
      await controller.setLooping(true); // Loops continuously on launch screen
      await controller.play();

      if (mounted) {
        setState(() => _videoReady = true);
      }
    } catch (_) {
      // Gracefully fall back to the studio hero photo if video backend is unavailable
      // (e.g., headless widget tests or unsupported simulator codec).
    }
  }

  void _replayVideo() {
    final controller = _videoController;
    if (controller != null && _videoReady) {
      controller.seekTo(Duration.zero);
      controller.play();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _entryController.dispose();
    _arrowController.dispose();
    super.dispose();
  }

  void _openConnectDevice() {
    _videoController?.pause();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 360),
        pageBuilder: (_, animation, _) => const ConnectDeviceScreen(),
        transitionsBuilder: (context, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return ClipPath(
            clipper: _WaveRevealClipper(progress: curved.value),
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: BuddyColors.creamBackground,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final maxHeight = constraints.maxHeight;
            final isWideScreen = maxWidth > 540;
            final stageWidth = isWideScreen ? 460.0 : maxWidth;
            final isCompactHeight = maxHeight < 700;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed cinematic 9:16 video stage
                Center(
                  child: SizedBox(
                    width: stageWidth,
                    height: double.infinity,
                    child: GestureDetector(
                      onTap: _replayVideo,
                      behavior: HitTestBehavior.opaque,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Seamless fallback studio photo while video loads
                          Image.asset(
                            BuddyAssets.lifestyleBeige,
                            fit: BoxFit.cover,
                            alignment: Alignment.center,
                          ),

                          // Live 1080p Google Veo wake-up video
                          AnimatedOpacity(
                            opacity: _videoReady ? 1.0 : 0.0,
                            duration: const Duration(milliseconds: 450),
                            curve: Curves.easeOut,
                            child: _videoReady && _videoController != null
                                ? FittedBox(
                                    fit: BoxFit.cover,
                                    alignment: const Alignment(0, -0.05),
                                    child: SizedBox(
                                      width: _videoController!.value.size.width,
                                      height:
                                          _videoController!.value.size.height,
                                      child: VideoPlayer(_videoController!),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),

                          // Soft top scrim for crisp minimal headline legibility
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment(0, -0.35),
                                colors: [
                                  Color(0xCCFAF6F0),
                                  Color(0x66FAF6F0),
                                  Color(0x00FAF6F0),
                                ],
                                stops: [0.0, 0.55, 1.0],
                              ),
                            ),
                          ),

                          // Subtle bottom warm fade strictly for the CTA corner
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment(0, 0.65),
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0x00FAF6F0),
                                  Color(0x66FAF6F0),
                                ],
                              ),
                            ),
                          ),

                          // Soft side blends when viewed in a wide desktop browser
                          if (isWideScreen) ...[
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.centerLeft,
                                  end: Alignment(-0.88, 0),
                                  colors: [
                                    BuddyColors.creamBackground,
                                    Color(0x00FAF6F0),
                                  ],
                                ),
                              ),
                            ),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment(0.88, 0),
                                  end: Alignment.centerRight,
                                  colors: [
                                    Color(0x00FAF6F0),
                                    BuddyColors.creamBackground,
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),

                // Refined MNC-grade foreground UI (minimal top copy only)
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: SizedBox(
                      width: stageWidth,
                      height: double.infinity,
                      child: Column(
                        children: [
                          SizedBox(height: isCompactHeight ? 24 : 44),

                          FadeTransition(
                            opacity: _badgeFade,
                            child: SlideTransition(
                              position: _badgeSlide,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'AI DESK COMPANION',
                                        style: GoogleFonts.plusJakartaSans(
                                          color: BuddyColors.textPrimary
                                              .withValues(alpha: 0.85),
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 2.3,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Your Focus',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize:
                                              stageWidth < 360 ? 30 : 35,
                                          fontWeight: FontWeight.w600,
                                          height: 1.04,
                                          letterSpacing: -1.1,
                                          color: BuddyColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Protected',
                                        style: GoogleFonts.instrumentSerif(
                                          fontSize:
                                              stageWidth < 360 ? 40 : 48,
                                          fontWeight: FontWeight.w400,
                                          fontStyle: FontStyle.italic,
                                          height: 0.96,
                                          letterSpacing: -0.4,
                                          color: BuddyColors.navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const Spacer(),
                        ],
                      ),
                    ),
                  ),
                ),

                // Signature curved bottom-right navy wave CTA button
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: SlideTransition(
                    position: _waveSlide,
                    child: _CurvedLaunchButton(
                      bottomInset: bottomPadding,
                      screenWidth: maxWidth,
                      arrowAnimation: _arrowController,
                      onTap: _openConnectDevice,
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

class _CurvedLaunchButton extends StatelessWidget {
  const _CurvedLaunchButton({
    required this.onTap,
    required this.bottomInset,
    required this.screenWidth,
    required this.arrowAnimation,
  });

  final VoidCallback onTap;
  final double bottomInset;
  final double screenWidth;
  final Animation<double> arrowAnimation;

  @override
  Widget build(BuildContext context) {
    final width = (screenWidth * 0.60).clamp(210.0, 265.0);
    final height = 104.0 + bottomInset;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: const _LaunchWavePainter(),
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: EdgeInsets.only(
                right: 26,
                bottom: bottomInset + 26,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Let's Go",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.1,
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedBuilder(
                    animation: arrowAnimation,
                    builder: (context, child) {
                      final t = arrowAnimation.value;
                      final nudge = t > 0.72
                          ? math.sin(((t - 0.72) / 0.28) * math.pi) * 4.5
                          : 0.0;
                      return Transform.translate(
                        offset: Offset(nudge, 0),
                        child: child,
                      );
                    },
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LaunchWavePainter extends CustomPainter {
  const _LaunchWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF111317)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.90,
        size.width * 0.30,
        size.height * 0.28,
        size.width * 0.66,
        size.height * 0.18,
      )
      ..cubicTo(
        size.width * 0.84,
        size.height * 0.13,
        size.width * 0.93,
        size.height * 0.08,
        size.width,
        0,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WaveRevealClipper extends CustomClipper<Path> {
  const _WaveRevealClipper({required this.progress});

  final double progress;

  @override
  Path getClip(Size size) {
    final origin = Offset(size.width - 64, size.height - 52);
    final maxRadius = math.sqrt(
          size.width * size.width + size.height * size.height,
        ) *
        1.15;
    final radius = 48.0 + (maxRadius * progress);

    return Path()..addOval(Rect.fromCircle(center: origin, radius: radius));
  }

  @override
  bool shouldReclip(covariant _WaveRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}
