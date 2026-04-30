import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_logo.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key, required this.onCompleted});

  final VoidCallback onCompleted;

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isSubmitting = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Şifre alanı zorunludur.';
    }
    if (text.length < 6) {
      return 'Şifre en az 6 karakter olmalı.';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Şifre tekrarı zorunludur.';
    }
    if (text != _passwordController.text) {
      return 'Şifreler eşleşmiyor.';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    try {
      final AuthActionResult result = await AuthService.instance.updatePassword(
        _passwordController.text,
      );

      if (!mounted) {
        return;
      }

      final String? message = result.message;
      if (message != null && message.isNotEmpty) {
        _showSnack(message);
      }

      widget.onCompleted();
    } catch (error) {
      if (!mounted) {
        return;
      }
      _showSnack(_mapAuthError(error), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? const Color(0xFF9F2D20) : null,
        ),
      );
  }

  String _mapAuthError(Object error) {
    if (error is AuthException) {
      final String msg = error.message.toLowerCase();
      if (msg.contains('password should be at least 6 characters')) {
        return 'Şifre en az 6 karakter olmalıdır.';
      } else if (msg.contains('same password')) {
        return 'Yeni şifren eski şifren ile aynı olamaz.';
      }
      return 'İşlem tamamlanamadı (${error.message}).';
    }
    return 'İşlem tamamlanamadı. Lütfen internet bağlantınızı kontrol edip tekrar deneyin.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          const _BlurredGreenBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.x3),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: _GlassCard(
                    child: Form(
                      key: _formKey,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const AppLogo(size: 56, showPremiumRing: true),
                              const SizedBox(width: AppSpacing.x2),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Şifre Yenileme',
                                      style: Theme.of(context).textTheme.headlineSmall,
                                    ),
                                    Text(
                                      'Yeni bir şifre belirle.',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.x4),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Yeni Şifre',
                              prefixIcon: Icon(Icons.lock_rounded),
                            ),
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: AppSpacing.x2),
                          TextFormField(
                            controller: _confirmPasswordController,
                            obscureText: true,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Yeni Şifre Tekrar',
                              prefixIcon: Icon(Icons.lock_reset_rounded),
                            ),
                            validator: _validateConfirmPassword,
                            onFieldSubmitted: (_) => _handleSubmit(),
                          ),
                          const SizedBox(height: AppSpacing.x4),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isSubmitting ? null : _handleSubmit,
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_rounded),
                              label: const Text('Şifreyi Güncelle'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlurredGreenBackground extends StatelessWidget {
  const _BlurredGreenBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[Color(0xFF245F2D), AppColors.greenPrimary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -50,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.white.withValues(alpha: 0.12),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.x3),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.86),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.62),
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
