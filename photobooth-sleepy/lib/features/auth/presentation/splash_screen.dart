import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

/// Tampil sebentar saat aplikasi memeriksa token tersimpan ke `GET /auth/me`.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('photobooth-sleepy', style: AppTheme.brandTitle),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
