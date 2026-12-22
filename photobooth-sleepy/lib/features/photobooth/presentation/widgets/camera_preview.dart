import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/photo_camera.dart';

enum CameraViewState { opening, ready, permissionDenied, failed, closed }

/// Pratinjau kamera yang dipotong sesuai rasio slot aktif (mode cover, bagian tengah),
/// sama dengan cara foto nanti dipotong ke slot. Juga menampilkan keadaan izin dan error.
class SlotCameraPreview extends StatelessWidget {
  const SlotCameraPreview({
    super.key,
    required this.camera,
    required this.state,
    required this.slotAspectRatio,
    required this.onRetry,
    required this.onOpenSettings,
    this.failureMessage,
    this.overlay,
  });

  final PhotoCamera camera;
  final CameraViewState state;

  /// Lebar/tinggi slot aktif dalam piksel asli template.
  final double slotAspectRatio;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;
  final String? failureMessage;

  /// Lapisan di atas pratinjau, misal angka countdown.
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final ratio = slotAspectRatio.isFinite && slotAspectRatio > 0 ? slotAspectRatio : 3 / 4;
    return AspectRatio(
      aspectRatio: ratio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: Colors.black,
          child: switch (state) {
            CameraViewState.ready => Stack(
                fit: StackFit.expand,
                children: [
                  FittedBox(
                    fit: BoxFit.cover,
                    clipBehavior: Clip.hardEdge,
                    child: SizedBox(
                      width: 1000 * camera.previewAspectRatio,
                      height: 1000,
                      child: camera.buildPreview(),
                    ),
                  ),
                  ?overlay,
                ],
              ),
            CameraViewState.opening || CameraViewState.closed =>
              const Center(child: CircularProgressIndicator(color: AppColors.white)),
            CameraViewState.permissionDenied => _Message(
                icon: Icons.no_photography_outlined,
                title: 'Izin kamera ditolak',
                message: 'Photobooth butuh akses kamera untuk mengambil foto. '
                    'Izinkan kamera di pengaturan aplikasi, lalu kembali ke sini.',
                actions: [
                  FilledButton(onPressed: onOpenSettings, child: const Text('Buka Pengaturan')),
                  TextButton(
                    onPressed: onRetry,
                    style: TextButton.styleFrom(foregroundColor: AppColors.white),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            CameraViewState.failed => _Message(
                icon: Icons.videocam_off_outlined,
                title: 'Kamera tidak dapat dibuka',
                message: failureMessage ?? 'Terjadi kesalahan pada kamera.',
                actions: [FilledButton(onPressed: onRetry, child: const Text('Coba Lagi'))],
              ),
          },
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.message, required this.actions});

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.sun, size: 40),
            const SizedBox(height: 12),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.white)),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: actions),
          ],
        ),
      ),
    );
  }
}
