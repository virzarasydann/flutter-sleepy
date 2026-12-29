import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../repositories/photo_camera.dart';

enum CameraViewState { opening, ready, permissionDenied, failed, closed }

class SlotCameraPreview extends StatelessWidget {
  const SlotCameraPreview({
    super.key,
    required this.camera,
    required this.state,
    required this.slotAspectRatio,
    required this.onRetry,
    required this.onOpenSettings,
    this.isCircleSlot = false,
    this.isOverlayTemplate = false,
    this.isRetaking = false,
    this.showFlash = false,
    this.failureMessage,
    this.overlay,
  });

  final PhotoCamera camera;
  final CameraViewState state;
  final double slotAspectRatio;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;
  final bool isCircleSlot;
  final bool isOverlayTemplate;
  final bool isRetaking;
  final bool showFlash;
  final String? failureMessage;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final ratio = slotAspectRatio.isFinite && slotAspectRatio > 0 ? slotAspectRatio : 3 / 4;
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape;
    final rawPreviewRatio = camera.previewAspectRatio;
    final effectivePreviewRatio = (isLandscape && rawPreviewRatio > 0 && rawPreviewRatio < 1)
        ? 1 / rawPreviewRatio
        : rawPreviewRatio;

    final previewContent = ColoredBox(
      color: AppColors.surfaceSoft,
      child: switch (state) {
        CameraViewState.ready => Stack(
            fit: StackFit.expand,
            children: [
              FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: 1000 * effectivePreviewRatio,
                  height: 1000,
                  child: camera.buildPreview(),
                ),
              ),
              if (isOverlayTemplate)
                IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.sun.withValues(alpha: 0.7), width: 2.5),
                      borderRadius: isCircleSlot ? null : BorderRadius.circular(24),
                      shape: isCircleSlot ? BoxShape.circle : BoxShape.rectangle,
                    ),
                  ),
                ),
              ?overlay,
              IgnorePointer(
                child: AnimatedOpacity(
                  opacity: showFlash ? 1 : 0,
                  duration: const Duration(milliseconds: 110),
                  child: const ColoredBox(color: AppColors.flash),
                ),
              ),
            ],
          ),
        CameraViewState.opening || CameraViewState.closed =>
          const Center(child: CircularProgressIndicator(color: AppColors.moss)),
        CameraViewState.permissionDenied => _Message(
            icon: Icons.no_photography_outlined,
            title: 'Izin kamera ditolak',
            message: 'Photobooth butuh akses kamera untuk mengambil foto. '
                'Izinkan kamera di pengaturan aplikasi, lalu kembali ke sini.',
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.sun, foregroundColor: AppColors.ink),
                onPressed: onOpenSettings,
                child: const Text('Buka Pengaturan'),
              ),
              TextButton(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        CameraViewState.failed => _Message(
            icon: Icons.videocam_off_outlined,
            title: 'Kamera tidak dapat dibuka',
            message: failureMessage ?? 'Terjadi kesalahan pada kamera.',
            actions: [
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.sun, foregroundColor: AppColors.ink),
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
      },
    );

    final borderColor = isRetaking ? AppColors.terracotta : AppColors.line;
    return AspectRatio(
      aspectRatio: ratio,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: isCircleSlot ? null : BorderRadius.circular(24),
          shape: isCircleSlot ? BoxShape.circle : BoxShape.rectangle,
          border: Border.all(color: borderColor, width: isRetaking ? 2.5 : 1.5),
          boxShadow: AppShadows.softCard,
        ),
        clipBehavior: Clip.antiAlias,
        child: previewContent,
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
            Icon(icon, color: AppColors.terracotta, size: 42),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: actions),
          ],
        ),
      ),
    );
  }
}
