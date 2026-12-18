import 'package:flutter/foundation.dart'
    show kIsWeb, debugPrint, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart' show PlatformException;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';
import 'notification_service.dart';
import 'supabase_service.dart';

/// Dilempar oleh [AuthService.signIn] saat akun belum mengonfirmasi email,
/// supaya UI bisa menawarkan kirim ulang email konfirmasi.
class EmailNotConfirmedException implements Exception {
  final String email;
  EmailNotConfirmedException(this.email);

  @override
  String toString() => 'Email belum dikonfirmasi. Cek inbox email kamu.';
}

/// Status link "Reset Password" dari email (sesi pemulihan Supabase)
class PasswordRecovery {
  PasswordRecovery._();

  /// true = link reset dibuka sebelum layar pembuka selesai
  static bool pending = false;

  /// true = layar pembuka selesai, navigator siap dipakai
  static bool appReady = false;
}

class AuthService {
  final SupabaseClient _auth = Supabase.instance.client;
  final SupabaseService _supabaseService = SupabaseService();

  /// Stream untuk memantau status login
  Stream<AuthState> get authStateChanges => _auth.auth.onAuthStateChange;

  /// Dapatkan user yang sedang login
  User? get currentUser => _auth.auth.currentUser;

  // ================= EMAIL / PASSWORD =================

  /// Sign up dengan email dan password.
  /// Mengembalikan true jika akun masih perlu konfirmasi email sebelum bisa login.
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    String role = 'customer',
  }) async {
    try {
      final response = await _auth.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'role': role},
      );

      // Hanya buat profile secara manual jika session aktif (user terautentikasi).
      // Jika email confirmation ON di Supabase, session bernilai null (anon),
      // sehingga tidak boleh dipanggil dari client (akan error RLS).
      // Profile akan dibuat oleh database trigger atau otomatis saat login pertama kali.
      if (response.session != null && response.user != null) {
        try {
          await _supabaseService.createUser(
            uid: response.user!.id,
            name: name,
            email: email,
            role: role,
          );
        } catch (e) {
          // Abaikan jika trigger DB sudah membuatnya lebih dulu
          debugPrint('createUser notice: $e');
        }
      }
      // Session null = Supabase menunggu konfirmasi email
      return response.session == null;
    } on AuthException catch (e) {
      throw _getCustomErrorMessage(e.message);
    } catch (e) {
      throw 'Terjadi kesalahan sistem: ${e.toString()}';
    }
  }

  /// Sign in dengan email dan password
  Future<void> signIn({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    try {
      final response = await _auth.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        var profile = await _supabaseService.getUserProfile(
          response.user!.id,
        );

        // Jika profil belum ada di public.users, buat sekarang karena user sudah terotentikasi
        if (profile == null) {
          final meta = response.user!.userMetadata;
          final name = (meta?['name'] as String?)?.isNotEmpty == true
              ? meta!['name'] as String
              : (response.user!.email?.split('@').first ?? 'Pengguna');
          final role = (meta?['role'] as String?)?.isNotEmpty == true
              ? meta!['role'] as String
              : expectedRole;

          try {
            await _supabaseService.createUser(
              uid: response.user!.id,
              name: name,
              email: response.user!.email ?? '',
              role: role,
            );
            profile = await _supabaseService.getUserProfile(response.user!.id);
          } catch (e) {
            debugPrint('Auto-create profile error on signIn: $e');
          }
        }

        if (profile != null && profile.role != expectedRole) {
          await _auth.auth.signOut();
          final roleText = profile.role == 'owner'
              ? 'Mitra Laundry'
              : 'Pengguna Biasa';
          final expectedText = expectedRole == 'owner'
              ? 'Mitra Laundry'
              : 'Pengguna Biasa';
          throw 'Akun ini terdaftar sebagai $roleText.\nTidak bisa masuk sebagai $expectedText.';
        }

        // Daftarkan FCM token perangkat sesuai role (Customer / Mitra)
        try {
          await NotificationService().registerUserToken(profile?.role ?? expectedRole);
        } catch (_) {}
      }
    } on AuthException catch (e) {
      debugPrint('signIn AuthException: ${e.statusCode} ${e.message}');
      final msg = e.message.toLowerCase();
      if (e.code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
        throw EmailNotConfirmedException(email);
      }
      throw _getCustomErrorMessage(e.message);
    } catch (e) {
      if (e is String || e is EmailNotConfirmedException) rethrow;
      debugPrint('signIn error: $e');
      throw 'Terjadi kesalahan sistem: $e';
    }
  }

  /// Kirim ulang email konfirmasi pendaftaran
  Future<void> resendConfirmationEmail(String email) async {
    try {
      await _auth.auth.resend(type: OtpType.signup, email: email);
    } on AuthException catch (e) {
      debugPrint('resendConfirmationEmail: ${e.statusCode} ${e.message}');
      final msg = e.message.toLowerCase();
      if (e.statusCode == '429' ||
          msg.contains('rate limit') ||
          msg.contains('security purposes')) {
        throw 'Terlalu sering mengirim email. Tunggu sekitar 1 menit lalu coba lagi.';
      }
      throw _getCustomErrorMessage(e.message);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Gagal mengirim ulang email: $e';
    }
  }

  // ================= GOOGLE OAUTH =================

  /// Login Google native (Android/iOS) → ID token → sesi Supabase.
  /// [defaultRole] dipakai untuk akun baru; akun lama harus cocok dengan perannya.
  Future<void> signInWithGoogle({String defaultRole = 'customer'}) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.android &&
            defaultTargetPlatform != TargetPlatform.iOS)) {
      throw 'Login Google hanya tersedia di aplikasi Android. Gunakan email & password.';
    }
    if (!SupabaseConfig.isGoogleConfigured) {
      throw 'Login Google belum diaktifkan. Gunakan email & password.';
    }

    final googleSignIn = GoogleSignIn(
      serverClientId: SupabaseConfig.googleServerClientId,
    );
    try {
      // Selalu tampilkan pemilih akun, jangan langsung pakai akun terakhir
      await googleSignIn.signOut();
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) throw 'Login Google dibatalkan.';

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) throw 'Token Google tidak valid. Coba lagi.';

      final response = await _auth.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: googleAuth.accessToken,
      );
      final user = response.user;
      if (user == null) throw 'Login Google gagal. Coba lagi.';

      var profile = await _supabaseService.getUserProfile(user.id);
      if (profile == null) {
        await _supabaseService.createUser(
          uid: user.id,
          name: googleUser.displayName ?? googleUser.email.split('@').first,
          email: googleUser.email,
          role: defaultRole,
        );
        profile = await _supabaseService.getUserProfile(user.id);
      }

      // Sama seperti login email: akun pelanggan tidak boleh masuk sebagai mitra, dan sebaliknya
      if (profile != null && profile.role != defaultRole) {
        await _auth.auth.signOut();
        await googleSignIn.signOut();
        final roleText = profile.role == 'owner' ? 'Mitra Laundry' : 'Pengguna Biasa';
        final expectedText = defaultRole == 'owner' ? 'Mitra Laundry' : 'Pengguna Biasa';
        throw 'Akun ini terdaftar sebagai $roleText.\nTidak bisa masuk sebagai $expectedText.';
      }

      try {
        await NotificationService().registerUserToken(profile?.role ?? defaultRole);
      } catch (_) {}
    } on AuthException catch (e) {
      debugPrint('signInWithGoogle AuthException: ${e.statusCode} ${e.message}');
      final msg = e.message.toLowerCase();
      if (msg.contains('provider is not enabled') || msg.contains('unsupported provider')) {
        throw 'Login Google belum diaktifkan di server. Gunakan email & password.';
      }
      if (msg.contains('audience') || msg.contains('id token')) {
        throw 'Konfigurasi Login Google tidak cocok (Client ID). Hubungi admin.';
      }
      throw _getCustomErrorMessage(e.message);
    } on PlatformException catch (e) {
      debugPrint('signInWithGoogle PlatformException: ${e.code} ${e.message}');
      final detail = '${e.code} ${e.message}';
      // ApiException 10 = DEVELOPER_ERROR: package/SHA-1 belum didaftarkan di OAuth client Android
      if (detail.contains('ApiException: 10')) {
        throw 'Login Google belum dikonfigurasi untuk versi aplikasi ini. Hubungi admin.';
      }
      if (e.code == GoogleSignIn.kNetworkError || detail.contains('ApiException: 7')) {
        throw 'Periksa koneksi internet Anda.';
      }
      if (detail.contains('ApiException: 12501')) throw 'Login Google dibatalkan.';
      throw 'Login Google gagal. Coba lagi.';
    } catch (e) {
      if (e is String) rethrow;
      debugPrint('signInWithGoogle error: $e');
      throw 'Terjadi kesalahan Google Sign-In.';
    }
  }

  // ================= LUPA PASSWORD =================

  /// Kirim email reset password. Email berisi link (untuk web) dan kode
  /// 6 digit (jika template email Supabase memuat {{ .Token }}).
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb ? Uri.base.origin : null,
      );
    } on AuthException catch (e) {
      debugPrint('sendPasswordReset: ${e.statusCode} ${e.message}');
      final msg = e.message.toLowerCase();
      if (e.statusCode == '429' || msg.contains('rate limit') || msg.contains('security purposes')) {
        throw 'Terlalu sering meminta reset. Tunggu sekitar 1 menit lalu coba lagi.';
      }
      throw _getCustomErrorMessage(e.message);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Gagal mengirim email reset: $e';
    }
  }

  /// Verifikasi kode 6 digit dari email reset password (membuat sesi login
  /// sementara sehingga password baru bisa disimpan).
  Future<void> verifyRecoveryCode({required String email, required String code}) async {
    try {
      await _auth.auth.verifyOTP(type: OtpType.recovery, email: email, token: code);
    } on AuthException catch (e) {
      debugPrint('verifyRecoveryCode: ${e.statusCode} ${e.message}');
      final msg = e.message.toLowerCase();
      if (msg.contains('expired') || msg.contains('invalid') || msg.contains('otp')) {
        throw 'Kode salah atau sudah kedaluwarsa. Minta kode baru.';
      }
      throw _getCustomErrorMessage(e.message);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Gagal memverifikasi kode: $e';
    }
  }

  // ================= PASSWORD UPDATE =================

  Future<void> updatePassword(String newPassword) async {
    try {
      await _auth.auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      throw _getCustomErrorMessage(e.message);
    } catch (e) {
      throw 'Gagal memperbarui kata sandi: $e';
    }
  }

  /// Ubah kata sandi dengan verifikasi kata sandi lama terlebih dahulu
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final email = _auth.auth.currentUser?.email;
    if (email != null && email.isNotEmpty) {
      try {
        await _auth.auth.signInWithPassword(
          email: email,
          password: oldPassword,
        );
      } on AuthException {
        throw 'Kata sandi lama yang Anda masukkan tidak sesuai.';
      } catch (e) {
        throw 'Gagal memverifikasi kata sandi lama: $e';
      }
    }
    await updatePassword(newPassword);
  }

  // ================= HAPUS AKUN =================

  /// Apakah akun aktif memakai login email & password.
  bool get hasPasswordProvider {
    final user = _auth.auth.currentUser;
    if (user == null) return false;
    final providers = user.appMetadata['providers'];
    if (providers is List) {
      return providers.any((p) => p.toString() == 'email');
    }
    return user.appMetadata['provider'] == 'email';
  }

  /// Menghapus akun yang sedang login secara permanen beserta seluruh data terkait
  /// melalui RPC `washora_delete_my_account` di Supabase (memenuhi kebijakan Play Store).
  Future<void> deleteAccount({String? password}) async {
    final user = _auth.auth.currentUser;
    if (user == null) {
      throw 'Sesi login tidak ditemukan. Silakan masuk kembali.';
    }

    // Re-autentikasi dengan kata sandi untuk akun email/password
    if (hasPasswordProvider) {
      final email = user.email;
      if (password == null || password.isEmpty) {
        throw 'Masukkan kata sandi Anda untuk konfirmasi penghapusan akun.';
      }
      if (email != null && email.isNotEmpty) {
        try {
          await _auth.auth.signInWithPassword(
            email: email,
            password: password,
          );
        } on AuthException {
          throw 'Kata sandi yang Anda masukkan tidak sesuai.';
        } catch (e) {
          throw 'Gagal memverifikasi kata sandi: $e';
        }
      }
    }

    // Cabut token push notification sebelum akun dihapus
    try {
      await NotificationService().unregisterUserToken();
    } catch (_) {}

    // Hapus akun & data melalui RPC SECURITY DEFINER di Supabase
    try {
      await _auth.rpc('washora_delete_my_account');
    } on PostgrestException catch (e) {
      debugPrint('deleteAccount RPC error: ${e.code} ${e.message}');
      final msg = e.message.toLowerCase();
      if (e.code == 'PGRST202' ||
          e.code == '42883' ||
          msg.contains('could not find the function') ||
          msg.contains('does not exist')) {
        throw 'Fungsi hapus akun belum diaktifkan di Supabase. '
            'Jalankan file supabase_hapus_akun.sql di Supabase SQL Editor terlebih dahulu.';
      }
      throw 'Gagal menghapus akun: ${e.message}';
    } catch (e) {
      if (e is String) rethrow;
      throw 'Gagal menghapus akun. Periksa koneksi internet lalu coba lagi.';
    }

    // Bersihkan seluruh data sesi & kredensial lokal
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('saved_email');
      await prefs.remove('saved_password');
      await prefs.remove('pref_user_name');
      await prefs.remove('pref_avatar_url');
    } catch (_) {}

    await signOut();
  }

  // ================= SIGN OUT =================

  Future<void> signOut() async {
    try {
      await NotificationService().unregisterUserToken();
    } catch (_) {}
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.signOut();
    } catch (_) {}
    try {
      await _auth.auth.signOut();
    } catch (_) {}
  }

  // ================= HELPER =================

  String _getCustomErrorMessage(String message) {
    final msg = message.toLowerCase();
    if (msg.contains('invalid login credentials') ||
        msg.contains('invalid_credentials')) {
      return 'Email atau password salah.';
    } else if (msg.contains('email not confirmed') ||
        msg.contains('email_not_confirmed')) {
      return 'Email belum dikonfirmasi. Cek inbox email kamu, atau hubungi admin untuk menonaktifkan konfirmasi email.';
    } else if (msg.contains('user already registered') ||
        msg.contains('already been registered')) {
      return 'Email sudah terdaftar. Silakan login.';
    } else if (msg.contains('email rate limit') || msg.contains('rate limit')) {
      return 'Batas kirim email Supabase tercapai. Matikan "Confirm email" di Dashboard Supabase agar bisa daftar langsung tanpa email.';
    } else if (msg.contains('invalid email')) {
      return 'Format email tidak valid.';
    } else if (msg.contains('password')) {
      return 'Password terlalu lemah, gunakan minimal 6 karakter.';
    } else if (msg.contains('network') || msg.contains('connection')) {
      return 'Periksa koneksi internet Anda.';
    }
    return 'Terjadi kesalahan: $message';
  }
}
