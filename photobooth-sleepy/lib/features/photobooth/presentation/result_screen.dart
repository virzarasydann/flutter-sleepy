import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/app_settings.dart';
import '../../../core/utils/external_url.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/share_link.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../gallery/presentation/gallery_screen.dart';
import '../data/result_io.dart';
import '../domain/composite_photo.dart';
import 'capture_session_provider.dart';
import 'result_providers.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(compositeResultProvider);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Hasil Foto'),
        leading: IconButton(
          tooltip: 'Kembali ke photobooth',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(RoutePaths.photobooth),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(captureSessionProvider.notifier).clear();
              context.go(RoutePaths.photobooth);
            },
            child: const Text('Ganti Template'),
          ),
          IconButton(
            key: const Key('result-home-button'),
            tooltip: 'Ke Beranda',
            onPressed: () => context.go(RoutePaths.home),
            icon: const Icon(Icons.home_outlined),
          ),
        ],
      ),
      body: result.when(
        loading: () => const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [CircularProgressIndicator(), SizedBox(height: 12), Text('Menyusun foto ke template...')],
          ),
        ),
        error: (error, _) => StatusView.error(error, onRetry: () => ref.invalidate(compositeResultProvider)),
        data: (files) => files == null
            ? StatusView(
                icon: Icons.photo_camera_outlined,
                title: 'Belum ada foto untuk disusun',
                message: 'Isi semua slot template di photobooth terlebih dahulu.',
                actionLabel: 'Ke Photobooth',
                onAction: () => context.go(RoutePaths.photobooth),
              )
            : _ResultView(files: files),
      ),
    );
  }
}

class _ResultView extends ConsumerWidget {
  const _ResultView({required this.files});

  final ResultFiles files;

  Future<void> _saveToDevice(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final name = 'photobooth-strip-${DateTime.now().millisecondsSinceEpoch}';
      await ref.read(deviceGallerySaverProvider)(files.png, name);
      messenger.showSnackBar(
        SnackBar(content: Text(kIsWeb ? 'Foto siap diunduh.' : 'Foto tersimpan di galeri HP.')),
      );
    } on DeviceSaveFailure catch (failure) {
      messenger.showSnackBar(SnackBar(
        content: Text(failure.message),
        action: failure.kind == DeviceSaveFailureKind.permissionDenied
            ? SnackBarAction(label: 'Pengaturan', onPressed: () => ref.read(appSettingsOpenerProvider)())
            : null,
      ));
    }
  }

  void _takeAgain(BuildContext context, WidgetRef ref) {
    final template = ref.read(captureSessionProvider)?.template;
    if (template == null) {
      context.go(RoutePaths.photobooth);
      return;
    }
    ref.read(captureSessionProvider.notifier).start(template);
    context.go(RoutePaths.photoboothWithTemplate(template.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(sessionProvider.select((session) => session.isLoggedIn));

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340, maxHeight: 460),
                child: AspectRatio(
                  aspectRatio: files.width / files.height,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      files.png,
                      key: const Key('result-image'),
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${files.width} × ${files.height} px · PNG ${formatFileSize(files.png.length)}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () => _saveToDevice(context, ref),
              icon: const Icon(Icons.download_rounded),
              label: Text(kIsWeb ? 'Unduh Foto' : 'Simpan ke Galeri HP'),
            ),
            const SizedBox(height: 12),
            const _ShareSection(),
            if (loggedIn) ...[
              const SizedBox(height: 12),
              const _AccountSaveSection(),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go(RoutePaths.photobooth),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Ubah Foto'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _takeAgain(context, ref),
                    icon: const Icon(Icons.replay),
                    label: const Text('Foto Lagi'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    key: const Key('result-go-home'),
                    onPressed: () => context.go(RoutePaths.home),
                    icon: const Icon(Icons.home_outlined, size: 18),
                    label: const Text('Ke Beranda'),
                  ),
                ),
                if (loggedIn) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton.icon(
                      key: const Key('result-go-gallery'),
                      onPressed: () => context.go(RoutePaths.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Galeri Saya'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareSection extends ConsumerWidget {
  const _ShareSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final share = ref.watch(shareControllerProvider);
    final controller = ref.read(shareControllerProvider.notifier);
    final token = share.token;
    final percent = (share.progress * 100).round();

    if (token == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (share.phase == SharePhase.uploading) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LinearProgressIndicator(value: share.progress),
                  const SizedBox(height: 8),
                  Text('Mengunggah foto untuk QR... $percent%', style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ] else ...[
            if (share.error != null) ...[
              Text(share.error!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.terracotta)),
              const SizedBox(height: 8),
            ],
            OutlinedButton.icon(
              onPressed: controller.share,
              icon: const Icon(Icons.qr_code_2),
              label: Text(share.phase == SharePhase.failed ? 'Coba Lagi' : 'Buat Kode QR'),
            ),
          ],
        ],
      );
    }

    final url = publicResultUrl(token);
    final expiresAt = share.upload?.expiresAt;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Pindai untuk membuka hasil foto',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
          ),
          const SizedBox(height: 12),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: QrImageView(
                key: const Key('share-qr'),
                data: url,
                size: 200,
                errorCorrectionLevel: QrErrorCorrectLevel.M,
                backgroundColor: AppColors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SelectableText(url, key: const Key('share-url'), textAlign: TextAlign.center),
          if (expiresAt != null) ...[
            const SizedBox(height: 2),
            Text(
              'Berlaku sampai ${formatTanggal(expiresAt)}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: url));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tautan disalin.')));
                    }
                  },
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Salin Tautan'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => ref.read(externalUrlOpenerProvider)(Uri.parse(url)),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Buka'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (share.phase == SharePhase.uploadingOriginal) ...[
            LinearProgressIndicator(value: share.progress),
            const SizedBox(height: 6),
            Text('Mengunggah file asli (PNG)... $percent%', textAlign: TextAlign.center),
          ] else if (share.originalMissing) ...[
            Text(
              share.error ?? 'File asli belum diunggah.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.terracotta),
            ),
            TextButton(onPressed: controller.share, child: const Text('Unggah File Asli Lagi')),
          ] else
            const Text(
              'File asli siap diunduh dari halaman hasil.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.moss, fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
        ],
      ),
    );
  }
}

class _AccountSaveSection extends ConsumerWidget {
  const _AccountSaveSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(accountSaveProvider);
    ref.listen(accountSaveProvider, (previous, next) {
      if (next.value != null && previous?.value == null) {
        ref.invalidate(galleryPhotosProvider);
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (saved.value != null)
          OutlinedButton.icon(
            onPressed: () => context.go(RoutePaths.gallery),
            icon: const Icon(Icons.check_circle, color: AppColors.moss),
            label: const Text('Tersimpan di Galeri Akun · Lihat'),
          )
        else
          OutlinedButton.icon(
            onPressed: saved.isLoading ? null : () => ref.read(accountSaveProvider.notifier).save(),
            icon: saved.isLoading
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.cloud_upload_outlined),
            label: Text(saved.isLoading ? 'Menyimpan...' : 'Simpan ke Galeri Akun'),
          ),
        if (saved.hasError) ...[
          const SizedBox(height: 6),
          Text(
            switch (saved.error) {
              ApiException(:final message) => message,
              _ => 'Gagal menyimpan ke galeri akun.',
            },
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.terracotta),
          ),
        ],
      ],
    );
  }
}
