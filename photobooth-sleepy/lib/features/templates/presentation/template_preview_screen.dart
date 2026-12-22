import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/status_view.dart';
import '../domain/template.dart';
import 'templates_provider.dart';
import 'widgets/template_slot_preview.dart';

/// Pratinjau satu template beserta letak slot fotonya.
///
/// Dari katalog, data template ikut dikirim lewat [initial] supaya tidak request ulang.
/// Bila dibuka langsung lewat URL, template dimuat dari `GET /templates/:id`.
class TemplatePreviewScreen extends ConsumerWidget {
  const TemplatePreviewScreen({super.key, required this.templateId, this.initial});

  final String templateId;
  final PhotoboothTemplate? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final template = initial;
    if (template != null) return _PreviewView(template: template);

    final detail = ref.watch(templateDetailProvider(templateId));
    return detail.when(
      data: (template) => _PreviewView(template: template),
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Pratinjau Template')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Pratinjau Template')),
        body: StatusView.error(error, onRetry: () => ref.invalidate(templateDetailProvider(templateId))),
      ),
    );
  }
}

class _PreviewView extends StatelessWidget {
  const _PreviewView({required this.template});

  final PhotoboothTemplate template;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(template.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: TemplateSlotPreview(template: template),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.photo_camera_outlined, size: 18),
                label: Text(template.hasSlots ? '${template.slotConfigs.length} foto' : 'Belum punya slot foto'),
              ),
              if (template.isOverlay)
                const Chip(avatar: Icon(Icons.layers_outlined, size: 18), label: Text('Bingkai di atas foto')),
            ],
          ),
          if (template.description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(template.description, style: textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: template.hasSlots
                ? () => context.go(RoutePaths.photoboothWithTemplate(template.id))
                : null,
            icon: const Icon(Icons.photo_camera),
            label: const Text('Pakai Template Ini'),
          ),
        ],
      ),
    );
  }
}
