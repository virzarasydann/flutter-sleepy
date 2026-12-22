import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../domain/template.dart';
import 'templates_provider.dart';

/// Katalog template sesuai hak penanya. Isi daftar sepenuhnya dari backend.
class TemplateCatalogScreen extends ConsumerWidget {
  const TemplateCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(templatesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Katalog Template')),
      body: templates.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(templatesProvider)),
        data: (items) {
          if (items.isEmpty) return const TemplatesEmptyView();
          return RefreshIndicator(
            onRefresh: () => ref.refresh(templatesProvider.future),
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.62,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) => _TemplateCard(template: items[index]),
            ),
          );
        },
      ),
    );
  }
}

/// Daftar template kosong. Guest diajak masuk karena template member hanya untuk user login.
class TemplatesEmptyView extends ConsumerWidget {
  const TemplatesEmptyView({super.key, this.onLogin});

  /// Aksi tombol masuk; bawaannya pindah ke halaman login.
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(sessionProvider.select((session) => session.isLoggedIn));
    if (loggedIn) {
      return const StatusView(
        icon: Icons.collections_outlined,
        title: 'Belum ada template',
        message: 'Belum ada template yang bisa dipakai saat ini.',
      );
    }
    return StatusView(
      icon: Icons.collections_outlined,
      title: 'Belum ada template',
      message: 'Template untuk tamu belum tersedia. Masuk untuk melihat template member.',
      actionLabel: 'Masuk untuk memakai template',
      onAction: onLogin ?? () => context.go(RoutePaths.login),
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template});

  final PhotoboothTemplate template;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => context.go(RoutePaths.templatePreviewFor(template.id), extra: template),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    template.hasSlots ? '${template.slotConfigs.length} foto' : 'Belum punya slot foto',
                    style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
