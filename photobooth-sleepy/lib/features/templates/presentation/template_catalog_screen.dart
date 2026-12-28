import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/role.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../domain/template.dart';
import 'templates_provider.dart';

enum _TemplateFilter { all, two, three, fourPlus, overlay }

class TemplateCatalogScreen extends ConsumerStatefulWidget {
  const TemplateCatalogScreen({super.key});

  @override
  ConsumerState<TemplateCatalogScreen> createState() => _TemplateCatalogScreenState();
}

class _TemplateCatalogScreenState extends ConsumerState<TemplateCatalogScreen> {
  _TemplateFilter _filter = _TemplateFilter.all;

  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(templatesProvider);
    final role = ref.watch(sessionProvider.select((s) => s.role));
    final isCreator = role == Role.admin || role == Role.superAdmin;
    final bottomSpace = 104.0 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Katalog Template'),
        actions: [
          if (isCreator)
            TextButton.icon(
              onPressed: () => context.push(RoutePaths.myTemplates),
              icon: const Icon(Icons.folder_copy_outlined, size: 18),
              label: const Text('Milikku'),
            ),
        ],
      ),
      body: templates.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(templatesProvider)),
        data: (items) {
          if (items.isEmpty) return const TemplatesEmptyView();
          final filtered = _applyFilter(items);
          return Column(
            children: [
              _FilterRow(
                selected: _filter,
                onSelected: (next) => setState(() => _filter = next),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Tidak ada template yang cocok.', style: TextStyle(color: AppColors.muted)),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => setState(() => _filter = _TemplateFilter.all),
                              child: const Text('Tampilkan Semua'),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(templatesProvider.future),
                        child: GridView.builder(
                          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomSpace),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 210,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.62,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) => _TemplateCard(template: filtered[index]),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<PhotoboothTemplate> _applyFilter(List<PhotoboothTemplate> items) {
    return switch (_filter) {
      _TemplateFilter.all => items,
      _TemplateFilter.two => items.where((t) => t.slotConfigs.length == 2).toList(),
      _TemplateFilter.three => items.where((t) => t.slotConfigs.length == 3).toList(),
      _TemplateFilter.fourPlus => items.where((t) => t.slotConfigs.length >= 4).toList(),
      _TemplateFilter.overlay => items.where((t) => t.isOverlay).toList(),
    };
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.selected, required this.onSelected});

  final _TemplateFilter selected;
  final ValueChanged<_TemplateFilter> onSelected;

  static const _options = [
    (_TemplateFilter.all, 'Semua'),
    (_TemplateFilter.two, '2 Foto'),
    (_TemplateFilter.three, '3 Foto'),
    (_TemplateFilter.fourPlus, '4+ Foto'),
    (_TemplateFilter.overlay, 'Overlay'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (value, label) = _options[index];
          final active = value == selected;
          return Material(
            color: active ? AppColors.moss : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => onSelected(value),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: active ? AppColors.moss : AppColors.line),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class TemplatesEmptyView extends ConsumerWidget {
  const TemplatesEmptyView({super.key, this.onLogin});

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
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(RoutePaths.templatePreviewFor(template.id), extra: template),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                template.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    template.hasSlots ? '${template.slotConfigs.length} foto' : 'Belum siap',
                    style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                  if (template.isOverlay) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.creamBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Overlay',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
