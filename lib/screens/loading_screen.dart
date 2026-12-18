import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../widgets/washora_logo.dart';
import 'forgot_password_screen.dart';
import 'role_selection_screen.dart';

/// Layar pembuka: latar putih (sama dengan splash bawaan Android), logo biru,
/// dan beberapa gelembung sabun yang naik pelan di belakangnya.
class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen>
    with TickerProviderStateMixin {
  static const Color _brandBlue = Color(0xFF2464BC);
  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);

  late final AnimationController _intro;
  late final AnimationController _bubbles;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _bubbles = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _navTimer = Timer(const Duration(milliseconds: 2000), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    PasswordRecovery.appReady = true;
    final recovery = PasswordRecovery.pending;
    PasswordRecovery.pending = false;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => recovery
            ? const ForgotPasswordScreen(fromRecoveryLink: true)
            : const RoleSelectionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _intro.dispose();
    _bubbles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final logoIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    final textIn = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.35, 1.0, curve: Curves.easeOut),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 220,
              height: 172,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (!reduceMotion)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: _bubbles,
                        builder: (context, _) => CustomPaint(
                          painter: _BubblePainter(
                            t: _bubbles.value,
                            color: _brandBlue,
                          ),
                        ),
                      ),
                    ),
                  FadeTransition(
                    opacity: logoIn,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.06),
                        end: Offset.zero,
                      ).animate(logoIn),
                      child: const WashoraLogo(size: 120),
                    ),
                  ),
                ],
              ),
            ),
            FadeTransition(
              opacity: textIn,
              child: Column(
                children: [
                  Text(
                    'Washora',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Laundry dekat rumah, tinggal pesan.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: _muted,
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

/// Gelembung sabun: tiap gelembung punya posisi, ukuran, dan jeda sendiri,
/// naik sambil bergoyang sedikit lalu memudar. Mengambil motif gelembung di logo.
class _BubblePainter extends CustomPainter {
  final double t;
  final Color color;

  const _BubblePainter({required this.t, required this.color});

  // (posisi x 0..1, jari-jari, jeda 0..1, kecepatan)
  static const _bubbles = <(double, double, double, double)>[
    (0.14, 5.0, 0.00, 1.0),
    (0.26, 3.0, 0.55, 1.4),
    (0.80, 6.0, 0.25, 0.9),
    (0.90, 3.5, 0.70, 1.2),
    (0.70, 2.5, 0.40, 1.6),
    (0.20, 4.0, 0.85, 1.1),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..style = PaintingStyle.fill;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final (x, r, delay, speed) in _bubbles) {
      final p = (t * speed + delay) % 1.0;
      // Naik dari bawah logo ke atas, dengan goyangan kecil ke samping
      final dy = size.height * (0.92 - 0.8 * p);
      final dx = size.width * x + math.sin((p + delay) * math.pi * 2) * 4;
      // Muncul cepat, memudar pelan di atas
      final alpha = p < 0.15 ? p / 0.15 : 1.0 - (p - 0.15) / 0.85;
      final c = Offset(dx, dy);

      fill.color = color.withValues(alpha: 0.10 * alpha);
      ring.color = color.withValues(alpha: 0.35 * alpha);
      canvas.drawCircle(c, r, fill);
      canvas.drawCircle(c, r, ring);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter old) => old.t != t;
}
