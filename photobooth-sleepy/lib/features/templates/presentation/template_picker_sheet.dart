import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/status_view.dart';
import '../domain/template.dart';
import 'template_catalog_screen.dart';
import 'templates_provider.dart';

/// Membuka bottom sheet pemilih template untuk photobooth.
/// Mengembalikan template yang dipilih, atau null bila ditutup.
Future<PhotoboothTemplate?> showTemplatePicker(BuildContext context) {
  return showModalBottomSheet<PhotoboothTemplate>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) => TemplatePickerSheet(
        scrollController: scrollController,
        // Tutup sheet dulu, baru pindah ke login lewat context halaman pemanggil.
        onLogin: () {
          Navigator.of(sheetContext).pop();
          context.go(RoutePaths.login);
        },
      ),
    ),
  );
}

/// Isi pemilih template. Template tanpa slot tampil tetapi tidak bisa dipilih.
class TemplatePickerSheet extends ConsumerWidget {
  const TemplatePickerSheet({super.key, this.scrollController, this.onLogin, this.onSelected});

  final ScrollController? scrollController;
  final VoidCallback? onLogin;

  /// Dipanggil saat template dipilih. Bawaannya menutup sheet dengan template itu.
  final ValueChanged<PhotoboothTemplate>? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(templatesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text('Pilih Template', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: templates.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(templatesProvider)),
            data: (items) {
              if (items.isEmpty) return TemplatesEmptyView(onLogin: onLogin);
              return ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: items.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _PickerTile(
                  template: items[index],
                  onSelected: onSelected ?? (template) => Navigator.of(context).pop(template),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({required this.template, required this.onSelected});

  final PhotoboothTemplate template;
  final ValueChanged<PhotoboothTemplate> onSelected;

  @override
  Widget build(BuildContext context) {
    final usable = template.hasSlots;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        enabled: usable,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: SizedBox(
          width: 52,
          height: 72,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain),
          ),
        ),
        title: Text(template.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          usable ? '${template.slotConfigs.length} foto' : 'Belum punya slot foto',
          style: const TextStyle(color: AppColors.muted),
        ),
        trailing: usable ? const Icon(Icons.chevron_right) : null,
        onTap: usable ? () => onSelected(template) : null,
      ),
    );
  }
}
