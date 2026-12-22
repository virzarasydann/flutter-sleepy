import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';

/// Tampilan penuh untuk keadaan kosong, gagal, atau info, dengan satu tombol aksi opsional.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  /// Gagal memuat data: pesan dari [ApiException] bila ada, plus tombol "Coba Lagi".
  factory StatusView.error(Object error, {Key? key, VoidCallback? onRetry}) {
    return StatusView(
      key: key,
      icon: Icons.cloud_off_outlined,
      title: 'Gagal memuat data',
      message: error is ApiException ? error.message : 'Terjadi kesalahan. Coba lagi.',
      actionLabel: onRetry == null ? null : 'Coba Lagi',
      onAction: onRetry,
      isError: true,
    );
  }

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: isError ? AppColors.dangerSoft : AppColors.mint,
              foregroundColor: isError ? AppColors.danger : AppColors.forest,
              child: Icon(icon, size: 30),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!, textAlign: TextAlign.center, style: textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
