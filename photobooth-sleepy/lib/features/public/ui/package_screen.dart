import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/provider_retry.dart';
import '../../../shared/widgets/status_view.dart';
import '../repositories/package_repository.dart';
import '../models/package_item.dart';

final packagesProvider = FutureProvider<List<PackageItem>>(
  (ref) => ref.watch(packageRepositoryProvider).list(),
  retry: noRetry,
);

class PackageScreen extends ConsumerWidget {
  const PackageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packages = ref.watch(packagesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paket Sewa'),
        leading: Navigator.of(context).canPop()
            ? null
            : IconButton(
                tooltip: 'Kembali ke Beranda',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(RoutePaths.home),
              ),
      ),
      body: packages.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(packagesProvider)),
        data: (items) {
          final active = items.where((item) => item.status == PackageStatus.aktif).toList();
          if (active.isEmpty) {
            return const StatusView(
              icon: Icons.sell_outlined,
              title: 'Belum ada paket',
              message: 'Paket sewa photobooth belum tersedia. Silakan cek lagi nanti.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(packagesProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: active.length + 1,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == active.length) {
                  return const Text(
                    'Pemesanan dan pembayaran belum tersedia di aplikasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  );
                }
                return _PackageCard(item: active[index]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({required this.item});

  final PackageItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: item.populer ? AppColors.sun : AppColors.line, width: item.populer ? 2 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.populer) ...[
              const PopularPackageBadge(),
              const SizedBox(height: 10),
            ],
            Text(item.name, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            if (item.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(item.description, style: textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  formatRupiah(item.harga),
                  style: textTheme.headlineSmall?.copyWith(color: AppColors.forest, fontWeight: FontWeight.w700),
                ),
                if (item.satuanLabel.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(item.satuanLabel, style: textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
                  ),
              ],
            ),
            if (item.catatan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(item.catatan, style: textTheme.bodySmall?.copyWith(color: AppColors.moss)),
            ],
          ],
        ),
      ),
    );
  }
}

class PopularPackageBadge extends StatelessWidget {
  const PopularPackageBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: AppColors.sun, borderRadius: BorderRadius.circular(999)),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, size: 14, color: AppColors.ink),
          SizedBox(width: 4),
          Flexible(
            child: Text(
              'Paling Populer',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
