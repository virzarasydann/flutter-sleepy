import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/utils/provider_retry.dart';
import '../../../core/utils/share_link.dart';
import '../../gallery/data/galleries_repository.dart';
import '../../gallery/domain/gallery_photo.dart';
import '../../gallery/domain/shared_photo.dart';
import '../data/result_io.dart';
import '../domain/composite_photo.dart';
import 'capture_session_provider.dart';

/// Hasil composite dari sesi foto yang lengkap, atau null bila sesi belum lengkap.
///
/// Dihitung ulang hanya bila sesi berubah (misal ada slot yang difoto ulang).
final compositeResultProvider = FutureProvider<ResultFiles?>((ref) async {
  final session = ref.watch(captureSessionProvider);
  if (session == null || !session.isComplete) return null;

  final template = session.template;
  final background = await ref.watch(templateBackgroundLoaderProvider)(template.backgroundImageUrl);
  return composeResultFiles(
    background: background,
    slots: session.slots,
    photos: session.orderedPhotos,
    isOverlay: template.isOverlay,
  );
}, retry: noRetry);

String? _templateIdFor(Ref ref) {
  final id = ref.read(captureSessionProvider)?.template.id;
  return isUuidV4(id) ? id : null;
}

String _messageOf(Object error) => error is ApiException ? error.message : 'Terjadi kesalahan. Coba lagi.';

enum SharePhase { idle, uploading, uploadingOriginal, done, failed }

/// Keadaan share QR. [upload] tetap disimpan setelah berhasil supaya retry hanya
/// mengulang langkah yang gagal, tidak mengunggah ulang file yang sama.
class ShareState {
  const ShareState({
    this.phase = SharePhase.idle,
    this.progress = 0,
    this.upload,
    this.originalUploaded = false,
    this.error,
  });

  final SharePhase phase;

  /// 0..1 untuk langkah upload yang sedang berjalan.
  final double progress;
  final ShareUpload? upload;
  final bool originalUploaded;
  final String? error;

  String? get token => upload?.token;

  /// File asli masih perlu diunggah (gagal sebelumnya atau belum dicoba).
  bool get originalMissing => upload != null && upload!.needsOriginalUpload && !originalUploaded;

  ShareState copyWith({
    SharePhase? phase,
    double? progress,
    ShareUpload? upload,
    bool? originalUploaded,
    String? error,
  }) {
    return ShareState(
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      upload: upload ?? this.upload,
      originalUploaded: originalUploaded ?? this.originalUploaded,
      error: error,
    );
  }
}

/// Alur share seperti web: JPG dulu untuk QR, lalu PNG asli memakai upload secret.
class ShareController extends Notifier<ShareState> {
  @override
  ShareState build() {
    // Hasil composite baru berarti foto baru: share lama tidak berlaku lagi.
    ref.watch(compositeResultProvider);
    return const ShareState();
  }

  GalleriesRepository get _repository => ref.read(galleriesRepositoryProvider);

  Future<void> share() async {
    final files = ref.read(compositeResultProvider).value;
    if (files == null || state.phase == SharePhase.uploading || state.phase == SharePhase.uploadingOriginal) return;

    var upload = state.upload;
    if (upload == null) {
      state = state.copyWith(phase: SharePhase.uploading, progress: 0);
      try {
        upload = await _repository.uploadShare(
          files.jpg,
          filename: 'photobooth-strip.jpg',
          templateId: _templateIdFor(ref),
          onSendProgress: (sent, total) => _progress(sent, total),
        );
      } catch (error) {
        if (!ref.mounted) return;
        state = state.copyWith(phase: SharePhase.failed, error: _messageOf(error));
        return;
      }
      if (!ref.mounted) return;
      state = state.copyWith(upload: upload, progress: 1);
    }

    if (!upload.needsOriginalUpload || state.originalUploaded) {
      state = state.copyWith(phase: SharePhase.done);
      return;
    }

    state = state.copyWith(phase: SharePhase.uploadingOriginal, progress: 0);
    try {
      await _repository.uploadShareOriginal(
        token: upload.token,
        uploadSecret: upload.uploadSecret!,
        pngBytes: files.png,
        onSendProgress: (sent, total) => _progress(sent, total),
      );
      if (!ref.mounted) return;
      state = state.copyWith(phase: SharePhase.done, originalUploaded: true, progress: 1);
    } catch (error) {
      if (!ref.mounted) return;
      // QR tetap bisa dipakai (versi kompres); file asli bisa dicoba unggah ulang.
      state = state.copyWith(phase: SharePhase.done, error: 'File asli gagal diunggah. ${_messageOf(error)}');
    }
  }

  void _progress(int sent, int total) {
    if (!ref.mounted || total <= 0) return;
    state = state.copyWith(progress: (sent / total).clamp(0.0, 1.0), error: state.error);
  }
}

final shareControllerProvider = NotifierProvider<ShareController, ShareState>(ShareController.new);

/// Simpan hasil ke galeri akun (`POST /galleries/upload`), khusus user login.
class AccountSaveController extends Notifier<AsyncValue<GalleryPhoto?>> {
  @override
  AsyncValue<GalleryPhoto?> build() {
    ref.watch(compositeResultProvider);
    return const AsyncData(null);
  }

  Future<void> save() async {
    final files = ref.read(compositeResultProvider).value;
    if (files == null || state.isLoading || state.value != null) return;
    state = const AsyncLoading();
    try {
      final photo = await ref.read(galleriesRepositoryProvider).upload(
            files.png,
            filename: 'photobooth-strip.png',
            templateId: _templateIdFor(ref),
          );
      if (!ref.mounted) return;
      state = AsyncData(photo);
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = AsyncError(ApiException(type: ApiErrorType.unknown, message: _messageOf(error)), stackTrace);
    }
  }
}

final accountSaveProvider = NotifierProvider<AccountSaveController, AsyncValue<GalleryPhoto?>>(
  AccountSaveController.new,
);
