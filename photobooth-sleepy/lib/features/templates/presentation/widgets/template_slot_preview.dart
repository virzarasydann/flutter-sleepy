import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/network_thumbnail.dart';
import '../../domain/slot_config.dart';
import '../../domain/template.dart';

/// Background template dengan kotak slot foto di atasnya.
///
/// Koordinat slot dalam piksel asli gambar, jadi ukuran asli gambar dibaca dulu,
/// lalu slot dikalikan faktor skala layar.
class TemplateSlotPreview extends ConsumerStatefulWidget {
  const TemplateSlotPreview({super.key, required this.template});

  final PhotoboothTemplate template;

  @override
  ConsumerState<TemplateSlotPreview> createState() => _TemplateSlotPreviewState();
}

class _TemplateSlotPreviewState extends ConsumerState<TemplateSlotPreview> {
  ImageProvider? _image;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Size? _imageSize;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(TemplateSlotPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.template.backgroundImageUrl != widget.template.backgroundImageUrl) _resolve();
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  void _resolve() {
    _stopListening();
    final url = widget.template.backgroundImageUrl;
    _imageSize = null;
    _failed = url.isEmpty;
    if (url.isEmpty) return;

    final image = ref.read(networkImageFactoryProvider)(url);
    final listener = ImageStreamListener(
      (info, _) {
        final size = Size(info.image.width.toDouble(), info.image.height.toDouble());
        info.dispose();
        if (mounted) setState(() => _imageSize = size);
      },
      onError: (error, stackTrace) {
        if (mounted) setState(() => _failed = true);
      },
    );
    final stream = image.resolve(createLocalImageConfiguration(context))..addListener(listener);
    _image = image;
    _stream = stream;
    _listener = listener;
  }

  void _stopListening() {
    if (_stream != null && _listener != null) _stream!.removeListener(_listener!);
    _stream = null;
    _listener = null;
  }

  @override
  Widget build(BuildContext context) {
    final size = _imageSize;
    if (_failed || size == null || size.isEmpty) {
      return AspectRatio(
        aspectRatio: 2 / 3,
        child: ColoredBox(
          color: AppColors.mint,
          child: Center(
            child: _failed
                ? const Icon(Icons.broken_image_outlined, color: AppColors.moss, size: 40)
                : const CircularProgressIndicator(),
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: size.width / size.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / size.width;
          return Stack(
            fit: StackFit.expand,
            children: [
              Image(image: _image!, fit: BoxFit.fill),
              for (final slot in widget.template.slotConfigs)
                Positioned(
                  left: slot.x * scale,
                  top: slot.y * scale,
                  width: slot.width * scale,
                  height: slot.height * scale,
                  child: _SlotBox(slot: slot),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SlotBox extends StatelessWidget {
  const _SlotBox({required this.slot});

  final SlotConfig slot;

  @override
  Widget build(BuildContext context) {
    final circle = slot.shape == SlotShape.circle;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.sun.withValues(alpha: 0.35),
        border: Border.all(color: AppColors.clay, width: 2),
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
      ),
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              '${slot.slotIndex}',
              style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
