import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_env.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  SupabaseClient get _client => Supabase.instance.client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthActionResult> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );

    return const AuthActionResult();
  }

  Future<AuthActionResult> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final AuthResponse response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: <String, dynamic>{'full_name': fullName.trim()},
    );

    if (response.session == null) {
      return const AuthActionResult(
        message:
            'Hesabın oluşturuldu. Giriş tamamlanmadan önce e-posta doğrulaması istenebilir.',
      );
    }

    return const AuthActionResult(message: 'Hesabın oluşturuldu.');
  }

  Future<AuthActionResult> signInWithGoogle() async {
    final bool launched = await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb ? null : AppEnv.authRedirectUrl,
    );

    if (!launched) {
      throw const AuthException('Google giriş akışı başlatılamadı.');
    }

    return const AuthActionResult(
      message:
          'Google girişi tarayıcıda açıldı. İşlemi tamamlayınca uygulamaya geri döneceksin.',
    );
  }

  Future<AuthActionResult> signInWithApple() async {
    final bool useNativeAppleFlow =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

    if (!useNativeAppleFlow) {
      final bool launched = await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: kIsWeb ? null : AppEnv.authRedirectUrl,
      );

      if (!launched) {
        throw const AuthException('Apple giriş akışı başlatılamadı.');
      }

      return const AuthActionResult(
        message:
            'Apple girişi tarayıcıda açıldı. İşlemi tamamlayınca uygulamaya geri döneceksin.',
      );
    }

    final String rawNonce = _client.auth.generateRawNonce();
    final String hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final AuthorizationCredentialAppleID credential =
        await SignInWithApple.getAppleIDCredential(
          scopes: <AppleIDAuthorizationScopes>[
            AppleIDAuthorizationScopes.email,
            AppleIDAuthorizationScopes.fullName,
          ],
          nonce: hashedNonce,
        );

    final String? idToken = credential.identityToken;
    if (idToken == null) {
      throw const AuthException(
        'Apple kimlik doğrulaması tamamlandı ama ID token alınamadı.',
      );
    }

    await _client.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );

    return const AuthActionResult();
  }

  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: kIsWeb ? null : AppEnv.authRedirectUrl,
    );
  }

  Future<AuthActionResult> updatePassword(String newPassword) async {
    await _client.auth.updateUser(
      UserAttributes(password: newPassword),
    );
    return const AuthActionResult(message: 'Şifren başarıyla güncellendi.');
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}

class AuthActionResult {
  const AuthActionResult({this.message});

  final String? message;
}
