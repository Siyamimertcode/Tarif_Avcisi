import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/services/auth_service.dart';
import '../../core/theme/app_theme.dart';

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Stack(
          children: <Widget>[
            const _BlurredGreenBackground(),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.x3),
                  child: TweenAnimationBuilder<double>(
                    duration: AppDurations.slow,
                    tween: Tween<double>(begin: 32, end: 0),
                    curve: Curves.easeOutCubic,
                    builder:
                        (BuildContext context, double value, Widget? child) {
                          final double opacity = (1 - (value / 32)).clamp(
                            0.0,
                            1.0,
                          );
                          return Opacity(
                            opacity: opacity,
                            child: Transform.translate(
                              offset: Offset(0, value),
                              child: child,
                            ),
                          );
                        },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: const _GlassAuthCard(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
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
          child: _GlowOrb(
            size: 280,
            color: AppColors.white.withValues(alpha: 0.12),
          ),
        ),
        Positioned(
          bottom: -70,
          left: -30,
          child: _GlowOrb(
            size: 240,
            color: AppColors.orangeSurface.withValues(alpha: 0.14),
          ),
        ),
        Positioned(
          top: 210,
          left: 40,
          child: _GlowOrb(
            size: 100,
            color: AppColors.premiumGoldSoft.withValues(alpha: 0.24),
          ),
        ),
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _GlassAuthCard extends StatelessWidget {
  const _GlassAuthCard();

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.borderLight.withValues(alpha: 0.92),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TabBar(
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: EdgeInsets.zero,
                    labelPadding: EdgeInsets.zero,
                    dividerColor: Colors.transparent,
                    labelStyle: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800),
                    unselectedLabelStyle: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                    labelColor: AppColors.white,
                    unselectedLabelColor: AppColors.textSecondary,
                    indicator: const BoxDecoration(
                      color: AppColors.greenPrimary,
                      borderRadius: BorderRadius.all(Radius.circular(10)),
                    ),
                    tabs: const <Tab>[
                      Tab(text: 'Giriş Yap'),
                      Tab(text: 'Kayıt Ol'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.x3),
                SizedBox(
                  height: 500,
                  child: TabBarView(
                    physics: const NeverScrollableScrollPhysics(),
                    children: <Widget>[
                      _AuthForm(isLogin: true),
                      _AuthForm(isLogin: false),
                    ],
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

class _AuthForm extends StatefulWidget {
  const _AuthForm({required this.isLogin});

  final bool isLogin;

  @override
  State<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<_AuthForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isSubmitting = false;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (widget.isLogin) {
      return null;
    }
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Ad Soyad alanı zorunludur.';
    }
    if (text.length < 3) {
      return 'Ad Soyad en az 3 karakter olmalı.';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'E-posta alanı zorunludur.';
    }
    if (!text.contains('@') || !text.contains('.')) {
      return 'Geçerli bir e-posta adresi gir.';
    }
    return null;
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
    if (widget.isLogin) {
      return null;
    }
    final String text = value ?? '';
    if (text.isEmpty) {
      return 'Şifre tekrarı zorunludur.';
    }
    if (text != _passwordController.text) {
      return 'Şifreler eşleşmiyor.';
    }
    return null;
  }

  Future<void> _handleSubmit({bool skipValidation = false}) async {
    if (_isSubmitting) {
      return;
    }

    final bool isValid =
        skipValidation || (_formKey.currentState?.validate() ?? false);
    if (!isValid) {
      return;
    }

    if (!widget.isLogin && !_acceptedTerms) {
      _showSnack(
        'Kullanıcı sözleşmesini ve gizlilik politikasını onaylamalısınız.',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    try {
      final AuthActionResult result = widget.isLogin
          ? await AuthService.instance.signInWithPassword(
              email: _emailController.text,
              password: _passwordController.text,
            )
          : await AuthService.instance.signUp(
              fullName: _nameController.text,
              email: _emailController.text,
              password: _passwordController.text,
            );

      if (!mounted) {
        return;
      }

      final String? message = result.message;
      if (message != null && message.isNotEmpty) {
        _showSnack(message);
      }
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

  Future<void> _handleGoogleSignIn() async {
    await _runSocialAction(AuthService.instance.signInWithGoogle);
  }

  Future<void> _handleAppleSignIn() async {
    await _runSocialAction(AuthService.instance.signInWithApple);
  }

  Future<void> _runSocialAction(
    Future<AuthActionResult> Function() action,
  ) async {
    if (_isSubmitting) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
    });

    try {
      final AuthActionResult result = await action();
      if (!mounted) {
        return;
      }

      final String? message = result.message;
      if (message != null && message.isNotEmpty) {
        _showSnack(message);
      }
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

  Future<void> _handlePasswordReset() async {
    final String? emailError = _validateEmail(_emailController.text);
    if (emailError != null) {
      _showSnack(emailError, isError: true);
      return;
    }

    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await AuthService.instance.sendPasswordReset(_emailController.text);
      if (!mounted) {
        return;
      }
      _showSnack('Şifre sıfırlama bağlantısı e-posta adresine gönderildi.');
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
      if (msg.contains('invalid login credentials')) {
        return 'E-posta veya şifre hatalı.';
      } else if (msg.contains('user already registered')) {
        return 'Bu e-posta adresi sistemde zaten kayıtlı.';
      } else if (msg.contains('password should be at least 6 characters')) {
        return 'Şifre en az 6 karakter olmalıdır.';
      } else if (msg.contains('email not confirmed')) {
        return 'E-posta adresiniz henüz onaylanmamış. Lütfen gelen kutunuzu kontrol edin.';
      } else if (msg.contains('security purposes') &&
          msg.contains('60 seconds')) {
        return 'Güvenliğiniz için bu işlemi 60 saniyede bir yapabilirsiniz. Lütfen biraz bekleyin.';
      } else if (msg.contains('missing email') ||
          msg.contains('invalid email')) {
        return 'Lütfen geçerli bir e-posta adresi girin.';
      } else if (msg.contains('too many requests')) {
        return 'Çok fazla istek gönderildi. Lütfen daha sonra tekrar deneyin.';
      } else if (msg.contains('provider is not enabled')) {
        return 'Bu giriş yöntemi şu anda aktif değil.';
      }
      return 'İşlem tamamlanamadı (${error.message}).';
    }
    return 'İşlem tamamlanamadı. Lütfen internet bağlantınızı kontrol edip tekrar deneyin.';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 8),
            if (!widget.isLogin) ...<Widget>[
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Ad Soyad',
                  prefixIcon: Icon(Icons.person_rounded),
                ),
                validator: _validateName,
              ),
              const SizedBox(height: 10),
            ],
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'E-posta',
                prefixIcon: Icon(Icons.mail_rounded),
              ),
              validator: _validateEmail,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              textInputAction: widget.isLogin
                  ? TextInputAction.done
                  : TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Şifre',
                prefixIcon: Icon(Icons.lock_rounded),
              ),
              validator: _validatePassword,
              onFieldSubmitted: (_) {
                if (widget.isLogin) {
                  _handleSubmit();
                }
              },
            ),
            if (!widget.isLogin) ...<Widget>[
              const SizedBox(height: 10),
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: true,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Şifre Tekrar',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
                validator: _validateConfirmPassword,
                onFieldSubmitted: (_) => _handleSubmit(),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _acceptedTerms,
                      onChanged: (bool? val) {
                        setState(() {
                          _acceptedTerms = val ?? false;
                        });
                      },
                      activeColor: AppColors.greenPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sözleşmeyi ve Gizlilik Politikasını okudum.',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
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
                    : const Icon(Icons.arrow_forward_rounded),
                label: Text(widget.isLogin ? 'Giriş Yap' : 'Kayıt Ol'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _handleAppleSignIn,
                icon: const Icon(Icons.apple_rounded),
                label: const Text('Apple ile Devam Et'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _isSubmitting ? null : _handleGoogleSignIn,
                icon: const Icon(Icons.g_mobiledata_rounded),
                label: const Text('Google ile Devam Et'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sosyal giriş gerekiyorsa güvenli tarayıcı akışı açılır ve oturum tamamlanınca uygulama otomatik güncellenir.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (widget.isLogin) ...<Widget>[
              const SizedBox(height: AppSpacing.x1),
              Center(
                child: TextButton(
                  onPressed: _isSubmitting ? null : _handlePasswordReset,
                  child: const Text('Şifremi Unuttum'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
