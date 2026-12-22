import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/notice_banner.dart';
import 'session_provider.dart';

/// Batas dari DTO backend: nama maksimal 20 karakter, password minimal 6.
const _nameMax = 20;
const _nameMin = 3;
const _passwordMin = 6;
final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  // Pesan validasi disamakan dengan form register web.
  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Username wajib diisi.';
    if (name.length < _nameMin) return 'Username minimal $_nameMin karakter.';
    if (name.length > _nameMax) return 'Username maksimal $_nameMax karakter.';
    return null;
  }

  String? _validateEmail(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Alamat email wajib diisi.';
    if (!_emailPattern.hasMatch(email)) return 'Format email tidak valid.';
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').isEmpty) return 'Kata sandi wajib diisi.';
    if (value!.length < _passwordMin) return 'Kata sandi minimal $_passwordMin karakter.';
    return null;
  }

  String? _validateConfirm(String? value) {
    if ((value ?? '').isEmpty) return 'Konfirmasi kata sandi wajib diisi.';
    if (value != _password.text) return 'Konfirmasi kata sandi tidak sama.';
    return null;
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
      if (mounted) context.go('${RoutePaths.login}?pesan=registrasi-berhasil');
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Buat Akun', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.forest,
                          fontWeight: FontWeight.w700,
                        )),
                    const SizedBox(height: 4),
                    const Text('Akun baru langsung menjadi member.', style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 20),
                    if (_error != null) ...[
                      NoticeBanner(message: _error!, variant: NoticeVariant.error),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const Key('register-name'),
                      controller: _name,
                      // Penghitung tampil, tapi ketikan tidak dipotong supaya pesan validasi jelas.
                      maxLength: _nameMax,
                      maxLengthEnforcement: MaxLengthEnforcement.none,
                      autofillHints: const [AutofillHints.username],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Username', hintText: 'Masukkan Username'),
                      validator: _validateName,
                    ),
                    const SizedBox(height: 4),
                    TextFormField(
                      key: const Key('register-email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Alamat Email', hintText: 'Masukkan Alamat Email'),
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('register-password'),
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.newPassword],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Kata Sandi', hintText: 'Masukkan Kata Sandi'),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('register-confirm'),
                      controller: _confirm,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        labelText: 'Konfirmasi Kata Sandi',
                        hintText: 'Ulangi Kata Sandi',
                      ),
                      validator: _validateConfirm,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Daftar Sekarang'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go(RoutePaths.login),
                      child: const Text('Sudah punya akun? Masuk'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
