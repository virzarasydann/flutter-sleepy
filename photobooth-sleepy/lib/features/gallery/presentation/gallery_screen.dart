import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/provider_retry.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../data/galleries_repository.dart';
import '../domain/gallery_photo.dart';

/// Foto di galeri akun user login (`GET /galleries`), terbaru lebih dulu.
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

/// Galeri akun: daftar foto hasil yang disimpan user, dengan hapus foto sendiri.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos = ref.watch(galleryPhotosProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Galeri Foto')),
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
          return RefreshIndicator(
            onRefresh: () => ref.refresh(galleryPhotosProvider.future),
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.7,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) => _GalleryTile(photo: items[index]),
            ),
          );
        },
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.photo});

  final GalleryPhoto photo;

  @override
  Widget build(BuildContext context) {
    final createdAt = photo.createdAt;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('gallery-photo-${photo.id}'),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (sheetContext) => _PhotoDetailSheet(photo: photo),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: NetworkThumbnail(url: photo.imageUrl, fit: BoxFit.contain)),
            if (createdAt != null)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  formatTanggal(createdAt),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PhotoDetailSheet extends ConsumerStatefulWidget {
  const _PhotoDetailSheet({required this.photo});

  final GalleryPhoto photo;

  @override
  ConsumerState<_PhotoDetailSheet> createState() => _PhotoDetailSheetState();
}

class _PhotoDetailSheetState extends ConsumerState<_PhotoDetailSheet> {
  bool _deleting = false;

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus foto ini?'),
        content: const Text('Foto akan dihapus dari galeri akun dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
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
    try {
      await ref.read(galleriesRepositoryProvider).delete(widget.photo.id);
      ref.invalidate(galleryPhotosProvider);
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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.6),
              child: NetworkThumbnail(url: widget.photo.imageUrl, fit: BoxFit.contain),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
              onPressed: _deleting ? null : _delete,
              icon: _deleting
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.delete_outline),
              label: const Text('Hapus Foto'),
            ),
          ],
        ),
      ),
    );
  }
}
