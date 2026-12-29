import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_settings.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/provider_retry.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/ui/session_provider.dart';
import '../../photobooth/repositories/result_io.dart';
import '../repositories/galleries_repository.dart';
import '../models/gallery_photo.dart';

final galleryPhotosProvider = FutureProvider<List<GalleryPhoto>>((ref) async {
  final userId = ref.watch(sessionProvider.select((session) => session.user?.id));
  if (userId == null) return const [];
  final photos = await ref.watch(galleriesRepositoryProvider).list();
  return [...photos]..sort((a, b) {
      final left = a.createdAt;
      final right = b.createdAt;
      if (left == null || right == null) return 0;
      return right.compareTo(left);
    });
}, retry: noRetry);

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  bool _selecting = false;
  final Set<String> _selectedIds = {};
  bool _deletingBatch = false;

  void _toggleSelectMode() {
    setState(() {
      _selecting = !_selecting;
      _selectedIds.clear();
    });
  }

  void _toggleId(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedIds.isEmpty || _deletingBatch) return;
    final count = _selectedIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Hapus $count foto?'),
        content: const Text('Foto yang dipilih akan dihapus dari galeri akun dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.terracotta),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingBatch = true);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(galleriesRepositoryProvider);
    var deleted = 0;
    try {
      for (final id in _selectedIds.toList()) {
        await repo.delete(id);
        deleted++;
      }
      ref.invalidate(galleryPhotosProvider);
      if (!mounted) return;
      setState(() {
        _deletingBatch = false;
        _selecting = false;
        _selectedIds.clear();
      });
      messenger.showSnackBar(SnackBar(content: Text('$deleted foto dihapus.')));
    } on ApiException catch (error) {
      if (deleted > 0) ref.invalidate(galleryPhotosProvider);
      if (!mounted) return;
      setState(() => _deletingBatch = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = ref.watch(galleryPhotosProvider);
    final bottomSpace = 104.0 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: photos.maybeWhen(
          data: (items) => Text(
            items.isEmpty ? 'Galeri Foto' : 'Galeri (${items.length})',
          ),
          orElse: () => const Text('Galeri Foto'),
        ),
        actions: [
          if (photos.value != null && photos.value!.isNotEmpty)
            TextButton(
              onPressed: _deletingBatch ? null : _toggleSelectMode,
              child: Text(_selecting ? 'Selesai' : 'Pilih'),
            ),
        ],
      ),
      body: photos.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(galleryPhotosProvider)),
        data: (items) {
          if (items.isEmpty) {
            return StatusView(
              icon: Icons.photo_library_outlined,
              title: 'Belum ada foto',
              message: 'Foto yang kamu simpan ke galeri akun dari halaman hasil akan muncul di sini.',
              actionLabel: 'Mulai Photobooth',
              onAction: () => context.go(RoutePaths.photobooth),
            );
          }

          final groups = _groupByDate(items);

          return Stack(
            children: [
              RefreshIndicator(
                onRefresh: () => ref.refresh(galleryPhotosProvider.future),
                child: CustomScrollView(
                  slivers: [
                    for (final group in groups) ...[
                      if (group.label != null)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          sliver: SliverToBoxAdapter(
                            child: Text(
                              group.label!,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ),
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(16, group.label == null ? 16 : 0, 16, 8),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 195,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.66,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final photo = group.photos[index];
                              final globalIndex = items.indexOf(photo);
                              return _FramelessFrameTile(
                                photo: photo,
                                selecting: _selecting,
                                selected: _selectedIds.contains(photo.id),
                                onTap: () {
                                  if (_selecting) {
                                    _toggleId(photo.id);
                                  } else {
                                    _openViewer(context, items, globalIndex);
                                  }
                                },
                                onLongPress: () {
                                  if (!_selecting) {
                                    setState(() {
                                      _selecting = true;
                                      _selectedIds.add(photo.id);
                                    });
                                  }
                                },
                              );
                            },
                            childCount: group.photos.length,
                          ),
                        ),
                      ),
                    ],
                    SliverToBoxAdapter(child: SizedBox(height: bottomSpace)),
                  ],
                ),
              ),
              if (_selecting && _selectedIds.isNotEmpty)
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 92 + MediaQuery.paddingOf(context).bottom,
                  child: Center(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _deletingBatch ? null : _deleteSelected,
                      icon: _deletingBatch
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                            )
                          : const Icon(Icons.delete_outline),
                      label: Text(_deletingBatch ? 'Menghapus...' : 'Hapus ${_selectedIds.length} Foto'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _openViewer(BuildContext context, List<GalleryPhoto> items, int initialIndex) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => _GalleryLightboxViewer(
          photos: items,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  List<_DateGroup> _groupByDate(List<GalleryPhoto> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final groups = <_DateGroup>[];
    String? currentLabel;
    var bucket = <GalleryPhoto>[];

    for (final photo in items) {
      final dt = photo.createdAt?.toLocal();
      final String? label;
      if (dt == null) {
        label = null;
      } else {
        final day = DateTime(dt.year, dt.month, dt.day);
        if (day == today) {
          label = 'Hari ini';
        } else if (day == yesterday) {
          label = 'Kemarin';
        } else {
          label = formatTanggal(dt);
        }
      }

      if (groups.isEmpty && bucket.isEmpty) {
        currentLabel = label;
        bucket.add(photo);
      } else if (label == currentLabel) {
        bucket.add(photo);
      } else {
        groups.add(_DateGroup(currentLabel, bucket));
        currentLabel = label;
        bucket = [photo];
      }
    }
    if (bucket.isNotEmpty) groups.add(_DateGroup(currentLabel, bucket));
    return groups;
  }
}

class _DateGroup {
  const _DateGroup(this.label, this.photos);

  final String? label;
  final List<GalleryPhoto> photos;
}

class _FramelessFrameTile extends StatelessWidget {
  const _FramelessFrameTile({
    required this.photo,
    required this.selecting,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final GalleryPhoto photo;
  final bool selecting;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: Key('gallery-photo-${photo.id}'),
      onTap: onTap,
      onLongPress: onLongPress,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: NetworkThumbnail(url: photo.imageUrl, fit: BoxFit.contain),
          ),
          if (selecting)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: selected ? AppColors.moss : AppColors.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.white : AppColors.moss,
                    width: 2,
                  ),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 16, color: AppColors.white)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _GalleryLightboxViewer extends ConsumerStatefulWidget {
  const _GalleryLightboxViewer({
    required this.photos,
    required this.initialIndex,
  });

  final List<GalleryPhoto> photos;
  final int initialIndex;

  @override
  ConsumerState<_GalleryLightboxViewer> createState() => _GalleryLightboxViewerState();
}

class _GalleryLightboxViewerState extends ConsumerState<_GalleryLightboxViewer> {
  late final PageController _pageController;
  late List<GalleryPhoto> _photos;
  late int _index;
  bool _deleting = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _photos = [...widget.photos];
    _index = widget.initialIndex.clamp(0, _photos.length - 1);
    _pageController = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  GalleryPhoto get _current => _photos[_index];

  Future<void> _saveToDevice() async {
    if (_saving || _current.imageUrl.isEmpty) return;
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await ref.read(templateBackgroundLoaderProvider)(_current.imageUrl);
      final name = 'photobooth-galeri-${DateTime.now().millisecondsSinceEpoch}';
      await ref.read(deviceGallerySaverProvider)(bytes, name);
      if (mounted) {
        messenger.showSnackBar(const SnackBar(content: Text('Foto tersimpan di galeri HP.')));
      }
    } on DeviceSaveFailure catch (failure) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(
          content: Text(failure.message),
          action: failure.kind == DeviceSaveFailureKind.permissionDenied
              ? SnackBarAction(label: 'Pengaturan', onPressed: () => ref.read(appSettingsOpenerProvider)())
              : null,
        ));
      }
    } on ApiException catch (error) {
      if (mounted) messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _copyLink() async {
    final url = _current.imageUrl;
    if (url.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tautan foto disalin.')));
    }
  }

  Future<void> _deleteCurrent() async {
    if (_deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus foto ini?'),
        content: const Text('Foto akan dihapus dari galeri akun dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.terracotta),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final targetId = _current.id;
    try {
      await ref.read(galleriesRepositoryProvider).delete(targetId);
      ref.invalidate(galleryPhotosProvider);
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Foto dihapus.')));
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final createdAt = _current.createdAt;
    return Scaffold(
      backgroundColor: AppColors.cameraErrBg,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: _photos.length,
              onPageChanged: (next) => setState(() => _index = next),
              itemBuilder: (context, i) => InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 64, 16, 92),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: NetworkThumbnail(url: _photos[i].imageUrl, fit: BoxFit.contain),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 10,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_index + 1} / ${_photos.length}',
                          style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                        if (createdAt != null)
                          Text(
                            formatTanggal(createdAt),
                            style: TextStyle(color: AppColors.white.withValues(alpha: 0.72), fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.white.withValues(alpha: 0.14),
                      foregroundColor: AppColors.white,
                      minimumSize: const Size(44, 44),
                    ),
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: AppShadows.shadowLg,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onPressed: _saving ? null : _saveToDevice,
                          icon: _saving
                              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.download_rounded, size: 18),
                          label: const Text('Simpan', style: TextStyle(fontSize: 13)),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onPressed: _copyLink,
                          icon: const Icon(Icons.link_rounded, size: 18),
                          label: const Text('Salin', style: TextStyle(fontSize: 13)),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.terracotta,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          ),
                          onPressed: _deleting ? null : _deleteCurrent,
                          icon: _deleting
                              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Hapus Foto', style: TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
