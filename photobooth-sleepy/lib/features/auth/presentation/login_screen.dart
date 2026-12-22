import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/notice_banner.dart';
import 'session_provider.dart';

/// Pesan dari query `?pesan=`, sama dengan web.
const _notices = {
  'registrasi-berhasil': ('Registrasi berhasil, silakan login', NoticeVariant.success),
  'sesi-berakhir': ('Sesi berakhir, silakan login kembali', NoticeVariant.info),
};

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.notice});

  /// Kunci pesan dari query `pesan`, misal `sesi-berakhir`.
  final String? notice;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Pesan sesi berakhir sudah tampil di layar ini, tandanya boleh dihapus.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(sessionProvider.notifier).acknowledgeExpired();
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).login(email: _email.text.trim(), password: _password.text);
      // Sesudah login, guard router memindahkan user ke home role-nya.
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notice = _notices[widget.notice];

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
                    Text('Masuk ke Akun', style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: AppColors.forest,
                          fontWeight: FontWeight.w700,
                        )),
                    const SizedBox(height: 4),
                    const Text('Gunakan akun photobooth-mu untuk menyimpan galeri.',
                        style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 20),
                    if (notice != null) ...[
                      NoticeBanner(message: notice.$1, variant: notice.$2),
                      const SizedBox(height: 16),
                    ],
                    if (_error != null) ...[
                      NoticeBanner(message: _error!, variant: NoticeVariant.error),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const Key('login-email'),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(labelText: 'Email', hintText: 'Masukkan Email'),
                      validator: (value) => (value ?? '').trim().isEmpty ? 'Email wajib diisi.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('login-password'),
                      controller: _password,
                      obscureText: _obscure,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Masukkan Password',
                        suffixIcon: IconButton(
                          tooltip: _obscure ? 'Tampilkan password' : 'Sembunyikan password',
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (value) => (value ?? '').isEmpty ? 'Password wajib diisi.' : null,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Masuk Sekarang'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.go(RoutePaths.register),
                      child: const Text('Belum punya akun? Daftar'),
                    ),
                    TextButton(
                      onPressed: () => context.go(RoutePaths.photobooth),
                      child: const Text('Lanjut sebagai tamu'),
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
