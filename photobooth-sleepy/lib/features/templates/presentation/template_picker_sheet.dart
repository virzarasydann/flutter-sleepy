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

enum _PickerFilter { all, two, three, fourPlus, overlay }

Future<PhotoboothTemplate?> showTemplatePicker(BuildContext context) {
  return showModalBottomSheet<PhotoboothTemplate>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.white,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => TemplatePickerSheet(
        scrollController: scrollController,
        onLogin: () {
          Navigator.of(sheetContext).pop();
          context.go(RoutePaths.login);
        },
      ),
    ),
  );
}

class TemplatePickerSheet extends ConsumerStatefulWidget {
  const TemplatePickerSheet({
    super.key,
    this.scrollController,
    this.onLogin,
    this.onSelected,
    this.bottomPadding = 24,
  });

  final ScrollController? scrollController;
  final VoidCallback? onLogin;
  final ValueChanged<PhotoboothTemplate>? onSelected;
  final double bottomPadding;

  @override
  ConsumerState<TemplatePickerSheet> createState() => _TemplatePickerSheetState();
}

class _TemplatePickerSheetState extends ConsumerState<TemplatePickerSheet> {
  _PickerFilter _filter = _PickerFilter.all;
  int _activeIndex = 0;
  PageController? _pageController;
  bool? _lastLandscape;

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  PageController _controllerFor(bool isLandscape) {
    if (_pageController != null && _lastLandscape == isLandscape) {
      return _pageController!;
    }
    _pageController?.dispose();
    _lastLandscape = isLandscape;
    _pageController = PageController(
      initialPage: _activeIndex,
      viewportFraction: isLandscape ? 0.42 : 0.68,
    );
    return _pageController!;
  }

  void _setFilter(_PickerFilter next) {
    if (_filter == next) return;
    setState(() {
      _filter = next;
      _activeIndex = 0;
    });
    _pageController?.jumpToPage(0);
  }

  List<PhotoboothTemplate> _applyFilter(List<PhotoboothTemplate> items) {
    final usable = items.where((t) => t.hasSlots).toList();
    final source = usable.isEmpty ? items : usable;
    return switch (_filter) {
      _PickerFilter.all => source,
      _PickerFilter.two => source.where((t) => t.slotConfigs.length == 2).toList(),
      _PickerFilter.three => source.where((t) => t.slotConfigs.length == 3).toList(),
      _PickerFilter.fourPlus => source.where((t) => t.slotConfigs.length >= 4).toList(),
      _PickerFilter.overlay => source.where((t) => t.isOverlay).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(templatesProvider);
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;

    if (isLandscape) {
      return templates.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(templatesProvider)),
        data: (items) {
          if (items.isEmpty) return TemplatesEmptyView(onLogin: widget.onLogin);
          final shown = _applyFilter(items);
          final controller = _controllerFor(true);
          final select = widget.onSelected ?? (t) => Navigator.of(context).pop(t);
          final safeIndex = shown.isEmpty ? 0 : _activeIndex.clamp(0, shown.length - 1);
          final active = shown.isEmpty ? null : shown[safeIndex];

          return Padding(
            padding: EdgeInsets.fromLTRB(12, 4, 20, widget.bottomPadding),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: shown.isEmpty
                      ? Center(
                          child: TextButton(
                            onPressed: () => _setFilter(_PickerFilter.all),
                            child: const Text('Tampilkan Semua Frame'),
                          ),
                        )
                      : _CarouselDeck(
                          items: shown,
                          activeIndex: safeIndex,
                          controller: controller,
                          onPageChanged: (idx) => setState(() => _activeIndex = idx),
                          onSelect: select,
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Pilih Template',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        _FilterChips(
                          selected: _filter,
                          onSelected: _setFilter,
                          compact: true,
                        ),
                        if (active != null) ...[
                          const SizedBox(height: 10),
                          _ActiveTemplatePanel(
                            template: active,
                            index: safeIndex,
                            total: shown.length,
                            onStart: active.hasSlots ? () => select(active) : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih Template',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              const Text(
                'Geser kiri-kanan untuk memilih frame photobooth.',
                style: TextStyle(fontSize: 12.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        _FilterChips(selected: _filter, onSelected: _setFilter),
        Expanded(
          child: templates.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(templatesProvider)),
            data: (items) {
              if (items.isEmpty) return TemplatesEmptyView(onLogin: widget.onLogin);
              final shown = _applyFilter(items);
              if (shown.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Tidak ada frame di kategori ini.', style: TextStyle(color: AppColors.muted)),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => _setFilter(_PickerFilter.all),
                        child: const Text('Tampilkan Semua'),
                      ),
                    ],
                  ),
                );
              }

              final safeIndex = _activeIndex.clamp(0, shown.length - 1);
              final active = shown[safeIndex];
              final controller = _controllerFor(false);
              final select = widget.onSelected ?? (t) => Navigator.of(context).pop(t);

              return Padding(
                padding: EdgeInsets.only(bottom: widget.bottomPadding),
                child: Column(
                  children: [
                    Expanded(
                      child: _CarouselDeck(
                        items: shown,
                        activeIndex: safeIndex,
                        controller: controller,
                        onPageChanged: (idx) => setState(() => _activeIndex = idx),
                        onSelect: select,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _ActiveTemplateFooter(
                        template: active,
                        index: safeIndex,
                        total: shown.length,
                        onStart: active.hasSlots ? () => select(active) : null,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.selected, required this.onSelected, this.compact = false});

  final _PickerFilter selected;
  final ValueChanged<_PickerFilter> onSelected;
  final bool compact;

  static const _options = [
    (_PickerFilter.all, 'Semua'),
    (_PickerFilter.two, '2 Foto'),
    (_PickerFilter.three, '3 Foto'),
    (_PickerFilter.fourPlus, '4+ Foto'),
    (_PickerFilter.overlay, 'Overlay'),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 34 : 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 20, vertical: compact ? 2 : 6),
        itemCount: _options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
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
                padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: active ? AppColors.moss : AppColors.line),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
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

class _CarouselDeck extends StatelessWidget {
  const _CarouselDeck({
    required this.items,
    required this.activeIndex,
    required this.controller,
    required this.onPageChanged,
    required this.onSelect,
  });

  final List<PhotoboothTemplate> items;
  final int activeIndex;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<PhotoboothTemplate> onSelect;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      itemCount: items.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) {
        final template = items[index];
        return AnimatedBuilder(
          animation: controller,
          builder: (context, child) {
            double page = activeIndex.toDouble();
            if (controller.hasClients && controller.position.haveDimensions) {
              page = controller.page ?? activeIndex.toDouble();
            }
            final dist = (page - index).abs().clamp(0.0, 1.0);
            final scale = 1.0 - (dist * 0.12);
            final opacity = 1.0 - (dist * 0.4);
            return Transform.scale(
              scale: scale,
              child: Opacity(opacity: opacity, child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: GestureDetector(
              onTap: () {
                if (index == activeIndex) {
                  if (template.hasSlots) onSelect(template);
                } else {
                  controller.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: index == activeIndex ? AppShadows.softCard : null,
                ),
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          width: double.infinity,
                          child: NetworkThumbnail(url: template.backgroundImageUrl, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      template.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink),
                    ),
                    Text(
                      template.hasSlots
                          ? (template.isOverlay
                              ? '${template.slotConfigs.length} foto · Overlay'
                              : '${template.slotConfigs.length} foto')
                          : 'Belum siap',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ActiveTemplateFooter extends StatelessWidget {
  const _ActiveTemplateFooter({
    required this.template,
    required this.index,
    required this.total,
    required this.onStart,
  });

  final PhotoboothTemplate template;
  final int index;
  final int total;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (total > 1) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < total.clamp(0, 8); i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == (index % 8) ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == (index % 8) ? AppColors.moss : AppColors.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sun,
              foregroundColor: AppColors.ink,
              iconColor: AppColors.ink,
            ),
            onPressed: onStart,
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text(onStart == null ? 'Frame belum punya slot' : 'Pakai Frame Ini'),
          ),
        ),
      ],
    );
  }
}

class _ActiveTemplatePanel extends StatelessWidget {
  const _ActiveTemplatePanel({
    required this.template,
    required this.index,
    required this.total,
    required this.onStart,
  });

  final PhotoboothTemplate template;
  final int index;
  final int total;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Frame ${index + 1} dari $total',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.moss),
        ),
        const SizedBox(height: 4),
        Text(
          template.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.ink),
        ),
        const SizedBox(height: 6),
        Text(
          template.hasSlots
              ? '${template.slotConfigs.length} slot foto${template.isOverlay ? ' · Bingkai Overlay' : ''}'
              : 'Belum punya slot foto',
          style: const TextStyle(fontSize: 13, color: AppColors.muted),
        ),
        if (template.description.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            template.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.sun,
            foregroundColor: AppColors.ink,
            iconColor: AppColors.ink,
          ),
          onPressed: onStart,
          icon: const Icon(Icons.photo_camera_rounded),
          label: Text(onStart == null ? 'Belum Siap' : 'Pakai Frame Ini'),
        ),
      ],
    );
  }
}
