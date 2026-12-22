import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/presentation/session_provider.dart';

/// Home publik: pintu masuk ke photobooth, katalog template, paket, dan info aplikasi.
/// Sengaja tidak memuat data dari server supaya selalu cepat tampil.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: AppColors.forest, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('photobooth-sleepy', style: AppTheme.brandTitle.copyWith(color: AppColors.sun)),
                  const SizedBox(height: 8),
                  Text(
                    session.isLoggedIn
                        ? 'Halo, ${session.user?.name ?? ''}! Siap berfoto hari ini?'
                        : 'Pilih template, berfoto, lalu bagikan hasilnya lewat QR.',
                    style: textTheme.bodyLarge?.copyWith(color: AppColors.white),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.sun, foregroundColor: AppColors.ink),
                    onPressed: () => context.go(RoutePaths.photobooth),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Mulai Photobooth'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _ShortcutTile(
              icon: Icons.collections_outlined,
              title: 'Katalog Template',
              subtitle: 'Lihat template yang bisa kamu pakai',
              onTap: () => context.go(RoutePaths.templates),
            ),
            _ShortcutTile(
              icon: Icons.sell_outlined,
              title: 'Paket Sewa',
              subtitle: 'Daftar paket photobooth untuk acara',
              onTap: () => context.go(RoutePaths.packages),
            ),
            _ShortcutTile(
              icon: Icons.info_outline,
              title: 'Tentang Aplikasi',
              subtitle: 'Cara kerja dan masa berlaku hasil foto',
              onTap: () => context.go(RoutePaths.about),
            ),
            if (!session.isLoggedIn) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go(RoutePaths.register),
                child: const Text('Daftar akun member'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.mint,
          foregroundColor: AppColors.forest,
          child: Icon(icon),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
