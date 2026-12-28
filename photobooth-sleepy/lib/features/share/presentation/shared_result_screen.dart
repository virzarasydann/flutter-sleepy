import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/external_url.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/network_thumbnail.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../gallery/data/galleries_repository.dart';
import '../../gallery/domain/shared_photo.dart';

enum _Phase { loading, ready, notFound, expired, error }

class SharedResultScreen extends ConsumerStatefulWidget {
  const SharedResultScreen({super.key, required this.token});

  final String token;

  @override
  ConsumerState<SharedResultScreen> createState() => _SharedResultScreenState();
}

class _SharedResultScreenState extends ConsumerState<SharedResultScreen> {
  static const _pollInterval = Duration(milliseconds: 2500);
  static const _maxPolls = 24;

  _Phase _phase = _Phase.loading;
  SharedPhoto? _photo;
  String _errorMessage = '';
  Timer? _pollTimer;
  int _pollCount = 0;
  bool _pollTimedOut = false;

  int _generation = 0;

  GalleriesRepository get _repository => ref.read(galleriesRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(SharedResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.token != widget.token) _reload();
  }

  @override
  void dispose() {
    _generation++;
    _pollTimer?.cancel();
    super.dispose();
  }

  void _reload() {
    setState(() => _phase = _Phase.loading);
    unawaited(_load());
  }

  Future<void> _load() async {
    final generation = ++_generation;
    _pollTimer?.cancel();
    _pollCount = 0;
    _pollTimedOut = false;
    try {
      final photo = await _repository.shareMetadata(widget.token);
      if (!mounted || generation != _generation) return;
      setState(() {
        _photo = photo;
        _phase = _Phase.ready;
      });
      _pollIfPending(generation);
    } catch (error) {
      if (!mounted || generation != _generation) return;
      final status = error is ApiException ? error.statusCode : null;
      setState(() {
        _phase = switch (status) {
          404 => _Phase.notFound,
          410 => _Phase.expired,
          _ => _Phase.error,
        };
        _errorMessage = error is ApiException ? error.message : ApiException.network().message;
      });
    }
  }

  void _pollIfPending(int generation) {
    final photo = _photo;
    if (photo == null || photo.hasOriginal || !photo.originalPending) return;
    if (_pollCount >= _maxPolls) {
      if (mounted) setState(() => _pollTimedOut = true);
      return;
    }

    _pollTimer = Timer(_pollInterval, () async {
      if (!mounted || generation != _generation) return;
      _pollCount++;
      try {
        final next = await _repository.shareMetadata(widget.token);
        if (!mounted || generation != _generation) return;
        setState(() => _photo = next);
      } catch (_) {
        if (!mounted || generation != _generation) return;
      }
      _pollIfPending(generation);
    });
  }

  Future<void> _download(ShareVariant variant) async {
    final url = _repository.shareFileUrl(widget.token, variant: variant, download: true);
    final opened = await ref.read(externalUrlOpenerProvider)(Uri.parse(url));
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka tautan unduhan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s.isLoggedIn));
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Hasil Foto'),
        leading: Navigator.of(context).canPop()
            ? null
            : IconButton(
                tooltip: 'Ke Beranda',
                icon: const Icon(Icons.home_outlined),
                onPressed: () => context.go(RoutePaths.home),
              ),
      ),
      body: switch (_phase) {
        _Phase.loading => const Center(child: CircularProgressIndicator()),
        _Phase.notFound => StatusView(
            icon: Icons.link_off,
            title: 'Tautan foto tidak ditemukan',
            message: 'Periksa kembali kode QR atau tautan yang Anda buka.',
            actionLabel: 'Ke Photobooth',
            onAction: () => context.go(RoutePaths.photobooth),
          ),
        _Phase.expired => StatusView(
            icon: Icons.timer_off_outlined,
            title: 'Tautan foto sudah kedaluwarsa',
            message: 'Tautan hasil photobooth berlaku selama 30 hari sejak foto dibuat.',
            actionLabel: 'Ke Photobooth',
            onAction: () => context.go(RoutePaths.photobooth),
          ),
        _Phase.error => StatusView(
            icon: Icons.cloud_off_outlined,
            title: 'Gagal memuat hasil foto',
            message: _errorMessage,
            actionLabel: 'Coba Lagi',
            onAction: _reload,
            isError: true,
          ),
        _Phase.ready => _ReadyView(
            token: widget.token,
            photo: _photo!,
            repository: _repository,
            pollTimedOut: _pollTimedOut,
            loggedIn: loggedIn,
            onRefresh: _reload,
            onDownload: _download,
          ),
      },
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({
    required this.token,
    required this.photo,
    required this.repository,
    required this.pollTimedOut,
    required this.loggedIn,
    required this.onRefresh,
    required this.onDownload,
  });

  final String token;
  final SharedPhoto photo;
  final GalleriesRepository repository;
  final bool pollTimedOut;
  final bool loggedIn;
  final VoidCallback onRefresh;
  final ValueChanged<ShareVariant> onDownload;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final width = photo.width;
    final height = photo.height;
    final expiresAt = photo.expiresAt;
    final previewVariant = photo.hasCompressed ? ShareVariant.compressed : ShareVariant.original;
    final originalSize = formatFileSize(photo.originalBytes);
    final compressedSize = formatFileSize(photo.compressedBytes);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          photo.templateName ?? 'Hasil Foto Photobooth',
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        if (expiresAt != null) ...[
          const SizedBox(height: 4),
          Text(
            'Berlaku sampai ${formatTanggal(expiresAt)}',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 16),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: (width != null && height != null && width > 0 && height > 0) ? width / height : 2 / 3,
                child: NetworkThumbnail(
                  url: repository.shareFileUrl(token, variant: previewVariant),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        if (photo.hasCompressed) ...[
          const SizedBox(height: 8),
          Text(
            'Pratinjau memakai versi kompres agar cepat dimuat. Pilih ukuran unduhan di bawah.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
          ),
        ],
        if (width != null && height != null) ...[
          const SizedBox(height: 4),
          Text('$width × $height px', textAlign: TextAlign.center, style: textTheme.bodySmall),
        ],
        const SizedBox(height: 20),
        if (photo.hasOriginal)
          _DownloadOption(
            button: FilledButton.icon(
              onPressed: () => onDownload(ShareVariant.original),
              icon: const Icon(Icons.download),
              label: const Text('Unduh Foto Asli'),
            ),
            caption: originalSize.isEmpty ? 'Format PNG' : 'PNG · $originalSize',
          )
        else if (photo.originalPending)
          _DownloadOption(
            button: pollTimedOut
                ? FilledButton.icon(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Periksa Foto Asli Lagi'),
                  )
                : const FilledButton(onPressed: null, child: Text('Menyiapkan Foto Asli...')),
            caption: pollTimedOut ? 'Belum selesai diunggah oleh pengirim' : 'PNG sedang diunggah',
          ),
        if (photo.hasCompressed) ...[
          const SizedBox(height: 12),
          _DownloadOption(
            button: OutlinedButton.icon(
              onPressed: () => onDownload(ShareVariant.compressed),
              icon: const Icon(Icons.download_outlined),
              label: const Text('Unduh Versi Kompres'),
            ),
            caption: compressedSize.isEmpty ? 'Format JPG' : 'JPG · $compressedSize',
          ),
        ],
        const SizedBox(height: 20),
        Text(
          'Siapa pun yang memiliki tautan atau kode QR ini dapat membuka dan mengunduh '
          'foto ini sampai masa berlakunya berakhir.',
          textAlign: TextAlign.center,
          style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextButton.icon(
                onPressed: () => context.go(RoutePaths.home),
                icon: const Icon(Icons.home_outlined, size: 18),
                label: const Text('Ke Beranda'),
              ),
            ),
            if (loggedIn) ...[
              const SizedBox(width: 10),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => context.go(RoutePaths.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('Galeri Saya'),
                ),
              ),
            ] else ...[
              const SizedBox(width: 10),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => context.go(RoutePaths.photobooth),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Ke Photobooth'),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _DownloadOption extends StatelessWidget {
  const _DownloadOption({required this.button, required this.caption});

  final Widget button;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        button,
        const SizedBox(height: 4),
        Text(caption, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
      ],
    );
  }
}
