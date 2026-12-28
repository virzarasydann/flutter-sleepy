import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_url.dart';

const _steps = [
  ('Pilih template', 'Template dimuat dari server, jumlah foto mengikuti slot pada template.'),
  ('Ambil foto', 'Kamera menghitung mundur lalu memotret satu per satu untuk setiap slot.'),
  ('Simpan dan bagikan', 'Hasil bisa disimpan ke galeri atau dibagikan lewat kode QR.'),
];

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
        leading: Navigator.of(context).canPop()
            ? null
            : IconButton(
                tooltip: 'Kembali ke Beranda',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(RoutePaths.home),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('photobooth-sleepy', style: AppTheme.brandTitle),
          const SizedBox(height: 8),
          Text(
            'Aplikasi photobooth versi mobile. Data template, galeri, dan hasil foto '
            'tersambung dengan layanan web yang sama.',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          Text('Cara kerja', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (final (index, step) in _steps.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.sun,
                foregroundColor: AppColors.ink,
                child: Text('${index + 1}'),
              ),
              title: Text(step.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(step.$2),
            ),
          const SizedBox(height: 16),
          Card(
            color: AppColors.mint,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tautan hasil photobooth berlaku selama 30 hari sejak foto dibuat.'),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.language, color: AppColors.forest),
            title: const Text('Buka versi web'),
            subtitle: const Text(AppConfig.publicResultBaseUrl),
            onTap: () => ref.read(externalUrlOpenerProvider)(Uri.parse(AppConfig.publicResultBaseUrl)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined, color: AppColors.forest),
            title: const Text('Lisensi'),
            onTap: () => showLicensePage(context: context, applicationName: 'photobooth-sleepy'),
          ),
        ],
      ),
    );
  }
}
