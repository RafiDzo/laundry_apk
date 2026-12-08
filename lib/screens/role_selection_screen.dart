import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/washora_logo.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  static const Color _brandBlue = Color(0xFF2464BC);
  static const Color _surface = Color(0xFFF8FAFC);
  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);

  String _selectedRole = 'customer';

  void _continueToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(role: _selectedRole),
      ),
    );
  }

  void _showInfoSheet({
    required String title,
    required List<({String heading, String body})> items,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
                const SizedBox(height: 16),
                for (int i = 0; i < items.length; i++) ...[
                  Text(
                    items[i].heading,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[i].body,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: _muted,
                      height: 1.5,
                    ),
                  ),
                  if (i < items.length - 1) const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCustomer = _selectedRole == 'customer';

    return Scaffold(
      backgroundColor: _surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Brand header row
                        Row(
                          children: [
                            const WashoraLogo(size: 32),
                            const SizedBox(width: 10),
                            Text(
                              'Washora',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: _ink,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Bantuan',
                              onPressed: () => _showInfoSheet(
                                title: 'Bantuan',
                                items: const [
                                  (
                                    heading: 'Pengguna',
                                    body:
                                        'Pilih peran Pengguna untuk memesan layanan laundry, mengatur penjemputan, dan memantau progres cucian.',
                                  ),
                                  (
                                    heading: 'Mitra Laundry',
                                    body:
                                        'Pilih peran Mitra jika Anda pemilik outlet untuk menerima order, mengatur layanan, dan melihat laporan omzet.',
                                  ),
                                ],
                              ),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white,
                                side: const BorderSide(color: _border),
                              ),
                              icon: const Icon(
                                Icons.help_outline_rounded,
                                size: 20,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 36),

                        // Heading
                        Text(
                          'Pilih peran Anda',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                            letterSpacing: -0.8,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Masuk sebagai pelanggan untuk memesan laundry, atau sebagai mitra untuk mengelola outlet Anda.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w400,
                            color: _muted,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Card 1: Pengguna
                        _RoleOptionCard(
                          title: 'Pengguna',
                          subtitle:
                              'Pesan laundry antar-jemput dan pantau cucianmu dengan praktis.',
                          selected: isCustomer,
                          illustrationBg: const Color(0xFFEBF3FF),
                          illustration: const CustomPaint(
                            size: Size(56, 56),
                            painter: _FoldedLaundryPainter(),
                          ),
                          onTap: () =>
                              setState(() => _selectedRole = 'customer'),
                        ),

                        const SizedBox(height: 14),

                        // Card 2: Mitra Laundry
                        _RoleOptionCard(
                          title: 'Mitra Laundry',
                          subtitle:
                              'Kelola pesanan masuk, layanan outlet, dan catatan omzet harian.',
                          selected: !isCustomer,
                          illustrationBg: const Color(0xFFFFF3E8),
                          illustration: const CustomPaint(
                            size: Size(56, 56),
                            painter: _LaundryStorefrontPainter(),
                          ),
                          onTap: () => setState(() => _selectedRole = 'owner'),
                        ),

                        const Spacer(),
                        const SizedBox(height: 28),

                        // Primary CTA button
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: FilledButton(
                            onPressed: _continueToLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: _brandBlue,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              child: Row(
                                key: ValueKey(_selectedRole),
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isCustomer
                                        ? 'Lanjutkan sebagai Pengguna'
                                        : 'Lanjutkan sebagai Mitra',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.1,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 19,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Minimal footer link
                        Center(
                          child: TextButton(
                            onPressed: () => _showInfoSheet(
                              title: 'Tentang Washora',
                              items: const [
                                (
                                  heading: 'Washora v1.0',
                                  body:
                                      'Aplikasi layanan laundry yang menghubungkan pelanggan dan mitra outlet secara cepat, transparan, dan mudah digunakan.',
                                ),
                              ],
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: _muted,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                            ),
                            child: Text(
                              'Tentang Washora',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RoleOptionCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final Color illustrationBg;
  final Widget illustration;
  final VoidCallback onTap;

  const _RoleOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.illustrationBg,
    required this.illustration,
    required this.onTap,
  });

  @override
  State<_RoleOptionCard> createState() => _RoleOptionCardState();
}

class _RoleOptionCardState extends State<_RoleOptionCard> {
  static const Color _brandBlue = Color(0xFF2464BC);
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final bgColor = selected ? const Color(0xFFF3F8FF) : Colors.white;
    final borderColor = selected
        ? _brandBlue
        : (_hovered ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.985 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: borderColor,
                width: selected ? 2.0 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: selected
                      ? _brandBlue.withValues(alpha: 0.08)
                      : const Color(0xFF0F172A).withValues(alpha: 0.04),
                  blurRadius: selected ? 18 : 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Spot illustration tile
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: widget.illustrationBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: widget.illustration),
                ),

                const SizedBox(width: 16),

                // Copy
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Crisp radio indicator
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? _brandBlue : Colors.transparent,
                    border: Border.all(
                      color: selected ? _brandBlue : const Color(0xFFCBD5E1),
                      width: 1.8,
                    ),
                  ),
                  child: AnimatedScale(
                    scale: selected ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    child: const Icon(
                      Icons.check_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ilustrasi flat tumpukan pakaian terlipat rapi untuk peran Pengguna.
class _FoldedLaundryPainter extends CustomPainter {
  const _FoldedLaundryPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 56;
    final sy = size.height / 56;
    canvas.save();
    canvas.scale(sx, sy);

    // Subtle ground shadow
    canvas.drawOval(
      const Rect.fromLTWH(9, 44, 38, 5),
      Paint()..color = const Color(0xFF2464BC).withValues(alpha: 0.12),
    );

    // Bottom folded layer (soft sky)
    final bottomRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, 34, 40, 11),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(bottomRect, Paint()..color = const Color(0xFF93C5FD));
    canvas.drawRRect(
      bottomRect,
      Paint()
        ..color = const Color(0xFF2464BC).withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Middle folded layer (crisp white)
    final midRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 24, 36, 11),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(midRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      midRect,
      Paint()
        ..color = const Color(0xFF93C5FD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    // Subtle fold crease on middle shirt
    canvas.drawLine(
      const Offset(16, 29.5),
      const Offset(40, 29.5),
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );

    // Top folded shirt (Washora Blue)
    final topRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(9, 13, 38, 12),
      const Radius.circular(5),
    );
    canvas.drawRRect(topRect, Paint()..color = const Color(0xFF2464BC));

    // Crisp folded collar on top shirt
    final collarPath = Path()
      ..moveTo(21, 13)
      ..lineTo(28, 19.5)
      ..lineTo(35, 13)
      ..close();
    canvas.drawPath(collarPath, Paint()..color = Colors.white);

    // Left and right collar lapels
    final lapelPaint = Paint()
      ..color = const Color(0xFFDBEAFE)
      ..style = PaintingStyle.fill;
    final leftLapel = Path()
      ..moveTo(21, 13)
      ..lineTo(28, 19.5)
      ..lineTo(23.5, 20.5)
      ..close();
    final rightLapel = Path()
      ..moveTo(35, 13)
      ..lineTo(28, 19.5)
      ..lineTo(32.5, 20.5)
      ..close();
    canvas.drawPath(leftLapel, lapelPaint);
    canvas.drawPath(rightLapel, lapelPaint);

    // Small button dot
    canvas.drawCircle(
      const Offset(28, 22.3),
      1.2,
      Paint()..color = const Color(0xFF93C5FD),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Ilustrasi flat gerai laundry dengan kanopi garis hangat untuk peran Mitra.
class _LaundryStorefrontPainter extends CustomPainter {
  const _LaundryStorefrontPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 56;
    final sy = size.height / 56;
    canvas.save();
    canvas.scale(sx, sy);

    // Subtle warm ground shadow
    canvas.drawOval(
      const Rect.fromLTWH(8, 45, 40, 5),
      Paint()..color = const Color(0xFFEA580C).withValues(alpha: 0.12),
    );

    // Building body
    final bodyRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(10, 21, 36, 25),
      bottomLeft: const Radius.circular(4),
      bottomRight: const Radius.circular(4),
    );
    canvas.drawRRect(bodyRect, Paint()..color = Colors.white);
    canvas.drawRRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Display window with mini front-load drum inside
    final windowRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 28, 14, 12),
      const Radius.circular(3),
    );
    canvas.drawRRect(windowRect, Paint()..color = const Color(0xFFDBEAFE));
    canvas.drawCircle(
      const Offset(21, 34),
      3.8,
      Paint()
        ..color = const Color(0xFF2464BC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    // Water arc inside washer drum
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(21, 34), radius: 2.6),
      0.1,
      2.94,
      false,
      Paint()..color = const Color(0xFF60A5FA),
    );

    // Shop door
    final doorRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(32, 30, 10, 16),
      topLeft: const Radius.circular(3),
      topRight: const Radius.circular(3),
    );
    canvas.drawRRect(doorRect, Paint()..color = const Color(0xFF2464BC));
    canvas.drawCircle(
      const Offset(34.6, 38.5),
      1.1,
      Paint()..color = const Color(0xFFFDE68A),
    );

    // Striped awning (5 neat alternating warm coral & cream panels)
    const stripeCount = 5;
    const awningLeft = 7.0;
    const awningWidth = 42.0;
    const stripeW = awningWidth / stripeCount;

    for (int i = 0; i < stripeCount; i++) {
      final isCoral = i.isEven;
      final color = isCoral ? const Color(0xFFF97316) : const Color(0xFFFFEDD5);
      final x = awningLeft + i * stripeW;

      final panelPath = Path()
        ..moveTo(x + (i == 0 ? 2 : 0), 11)
        ..lineTo(x + stripeW - (i == stripeCount - 1 ? 2 : 0), 11)
        ..lineTo(x + stripeW, 21)
        ..lineTo(x, 21)
        ..close();
      canvas.drawPath(panelPath, Paint()..color = color);

      // Scalloped bottom curve per stripe
      canvas.drawArc(
        Rect.fromLTWH(x, 17.5, stripeW, 7),
        0,
        3.14159,
        true,
        Paint()..color = color,
      );
    }

    // Crisp top roof bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8.5, 9.5, 39, 3),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFFEA580C),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
