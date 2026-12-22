import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/api_exception.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/network_thumbnail.dart';
import '../../../../shared/widgets/status_view.dart';
import '../../../templates/data/templates_repository.dart';
import '../../../templates/domain/template.dart';
import '../editor_providers.dart';
import '../template_labels.dart';

/// Daftar template untuk editor: "Template Saya" (Admin) dan "Kelola Template" (Super Admin).
///
/// Sama seperti tabel di editor web: semua bisa edit dan pratinjau. Hanya Super Admin
/// ([canManage]) yang bisa mengubah status dan akses langsung. Hapus tersedia untuk
/// Super Admin, dan untuk Admin hanya pada template draft.
class TemplateAdminList extends ConsumerWidget {
  const TemplateAdminList({super.key, required this.provider, required this.canManage});

  final FutureProvider<List<PhotoboothTemplate>> provider;
  final bool canManage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(provider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(provider)),
          data: (templates) {
            if (templates.isEmpty) {
              return StatusView(
                icon: Icons.dashboard_customize_outlined,
                title: 'Belum ada template tersimpan',
                message: 'Buat template pertama dari editor.',
                actionLabel: 'Buat Template',
                onAction: () => context.push(RoutePaths.editor),
              );
            }
            return RefreshIndicator(
              onRefresh: () => ref.refresh(provider.future),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: templates.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) => _TemplateTile(template: templates[index], canManage: canManage),
              ),
            );
          },
        );
  }
}

class _TemplateTile extends ConsumerWidget {
  const _TemplateTile({required this.template, required this.canManage});

  final PhotoboothTemplate template;
  final bool canManage;

  bool get _canDelete => canManage || template.status == TemplateStatus.draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      key: Key('template-row-${template.id}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openEditor(context),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 56,
                  height: 76,
                  child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(template.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (template.description.isNotEmpty)
                      Text(
                        template.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _Chip('${template.slot} slot'),
                        _Chip(templateStatusLabel(template.status), highlight: template.status == TemplateStatus.published),
                        _Chip(templateAccessLabel(template.accessLevel)),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<_Action>(
                key: Key('template-menu-${template.id}'),
                tooltip: 'Aksi template',
                onSelected: (action) => _run(context, ref, action),
                itemBuilder: (context) => [
                  const PopupMenuItem(value: _Edit(), child: Text('Edit')),
                  const PopupMenuItem(value: _Preview(), child: Text('Pratinjau')),
                  if (canManage) ...[
                    const PopupMenuDivider(),
                    for (final status in TemplateStatus.values)
                      if (status != template.status)
                        PopupMenuItem(value: _SetStatus(status), child: Text('Jadikan ${templateStatusLabel(status)}')),
                    for (final access in TemplateAccess.values)
                      if (access != template.accessLevel)
                        PopupMenuItem(value: _SetAccess(access), child: Text('Akses: ${templateAccessLabel(access)}')),
                  ],
                  if (_canDelete) ...[
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: _Delete(),
                      child: Text('Hapus', style: TextStyle(color: AppColors.danger)),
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

  void _openEditor(BuildContext context) => context.push(RoutePaths.editorFor(template.id), extra: template);

  Future<void> _run(BuildContext context, WidgetRef ref, _Action action) async {
    final repository = ref.read(templatesRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    // Diambil sebelum await: tile bisa sudah hilang dari daftar saat request selesai.
    final container = ProviderScope.containerOf(context, listen: false);
    void refresh() => refreshTemplateLists(container.invalidate);
    void say(String message) => messenger.showSnackBar(SnackBar(content: Text(message)));
    String reason(Object error) => error is ApiException ? error.message : 'Coba lagi.';

    switch (action) {
      case _Edit():
        _openEditor(context);
      case _Preview():
        context.push(RoutePaths.templatePreviewFor(template.id), extra: template);
      case _SetStatus(:final status):
        try {
          await repository.updateSettings(template.id, status: status);
          say('Status template "${template.name}" diubah menjadi ${status.name}.');
        } catch (error) {
          say('Gagal mengubah status template: ${reason(error)}');
        }
        refresh();
      case _SetAccess(:final access):
        try {
          await repository.updateSettings(template.id, accessLevel: access);
          say('Akses template "${template.name}" diubah menjadi ${access.name}.');
        } catch (error) {
          say('Gagal mengubah akses template: ${reason(error)}');
        }
        refresh();
      case _Delete():
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Hapus template?'),
            content: Text('Template "${template.name}" akan dihapus permanen.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus'),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        try {
          await repository.delete(template.id);
          say('Template "${template.name}" berhasil dihapus.');
          refresh();
        } catch (error) {
          say('Gagal menghapus template: ${reason(error)}');
        }
    }
  }
}

sealed class _Action {
  const _Action();
}

class _Edit extends _Action {
  const _Edit();
}

class _Preview extends _Action {
  const _Preview();
}

class _SetStatus extends _Action {
  const _SetStatus(this.status);

  final TemplateStatus status;
}

class _SetAccess extends _Action {
  const _SetAccess(this.access);

  final TemplateAccess access;
}

class _Delete extends _Action {
  const _Delete();
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {this.highlight = false});

  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: highlight ? AppColors.mint : AppColors.mist,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.forest)),
    );
  }
}
