import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../screens/role_selection_screen.dart';
import '../services/auth_service.dart';
import 'quick_snackbar.dart';

/// Menampilkan dialog konfirmasi penghapusan akun permanen (sesuai kebijakan Google Play).
Future<void> showDeleteAccountDialog(
  BuildContext context, {
  bool isOwner = false,
}) async {
  final deleted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _DeleteAccountDialog(isOwner: isOwner),
  );

  if (deleted == true && context.mounted) {
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
      (route) => false,
    );
    messenger.showQuickSnackBar(
      SnackBar(
        content: Text(
          'Akun Washora Anda telah dihapus secara permanen.',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF0F172A),
      ),
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  final bool isOwner;
  const _DeleteAccountDialog({required this.isOwner});

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  static const Color _danger = Color(0xFFDC2626);
  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);

  final AuthService _authService = AuthService();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _isDeleting = false;
  String? _errorText;

  bool get _needsPassword => _authService.hasPasswordProvider;

  bool get _canSubmit {
    if (_isDeleting) return false;
    final val = _confirmController.text.trim();
    if (_needsPassword) return val.isNotEmpty;
    return val.toUpperCase() == 'HAPUS';
  }

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submitDelete() async {
    if (!_canSubmit) return;

    setState(() {
      _isDeleting = true;
      _errorText = null;
    });

    try {
      await _authService.deleteAccount(
        password: _needsPassword ? _confirmController.text : null,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDeleting = false;
        _errorText = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _authService.currentUser?.email ?? '';

    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      contentPadding: const EdgeInsets.fromLTRB(22, 20, 22, 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      title: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Color(0xFFFEF2F2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.delete_forever_rounded,
              color: _danger,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Hapus Akun Permanen?',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: _ink,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (email.isNotEmpty) ...[
              Text(
                'Akun: $email',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
            ],
            Text(
              'Tindakan ini tidak dapat dibatalkan. Data berikut akan dihapus secara permanen:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: _muted,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bullet('Profil akun, email login, dan preferensi Anda'),
                  const SizedBox(height: 4),
                  _bullet('Riwayat pesanan, ulasan, chat, dan notifikasi'),
                  if (widget.isOwner) ...[
                    const SizedBox(height: 4),
                    _bullet('Data outlet laundry & pengaturan layanan Mitra'),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _needsPassword
                  ? 'Masukkan kata sandi Anda untuk konfirmasi:'
                  : 'Ketik HAPUS untuk mengonfirmasi penghapusan akun:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _confirmController,
              enabled: !_isDeleting,
              obscureText: _needsPassword ? _obscurePassword : false,
              onChanged: (_) => setState(() => _errorText = null),
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _ink,
              ),
              decoration: InputDecoration(
                hintText: _needsPassword ? 'Kata sandi akun' : 'Ketik HAPUS',
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF94A3B8),
                ),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                suffixIcon: _needsPassword
                    ? IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 19,
                          color: const Color(0xFF94A3B8),
                        ),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _danger, width: 1.5),
                ),
              ),
            ),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _danger,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isDeleting ? null : () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(foregroundColor: _muted),
          child: Text(
            'Batal',
            style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
          ),
        ),
        FilledButton(
          onPressed: _canSubmit ? _submitDelete : null,
          style: FilledButton.styleFrom(
            backgroundColor: _danger,
            disabledBackgroundColor: _danger.withValues(alpha: 0.4),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isDeleting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(
                  'Hapus Permanen',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _bullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, size: 5, color: _danger),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF991B1B),
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
