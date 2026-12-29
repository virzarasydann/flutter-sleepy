import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'ring_spinner.dart';

/// Pembuat ImageProvider untuk gambar dari server. Bawaannya memakai cache disk;
/// test menggantinya supaya tidak ada request jaringan.
final networkImageFactoryProvider = Provider<ImageProvider Function(String url)>(
  (ref) => (url) => CachedNetworkImageProvider(url),
);

/// Gambar dari server dengan placeholder saat URL kosong, sedang dimuat, atau gagal.
class NetworkThumbnail extends ConsumerWidget {
  const NetworkThumbnail({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
  });

  /// URL lengkap, biasanya hasil `resolveAssetUrl`.
  final String url;
  final BoxFit fit;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (url.isEmpty) return _placeholder(placeholderIcon);

    return Image(
      image: ref.watch(networkImageFactoryProvider)(url),
      fit: fit,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return _loading();
      },
      errorBuilder: (context, error, stackTrace) => _placeholder(Icons.broken_image_outlined),
    );
  }

  // spinner saat loading
  Widget _loading() {
    return const ColoredBox(
      color: AppColors.mint,
      child: Center(child: RingSpinner(size: 28)),
    );
  }

  Widget _placeholder(IconData icon) {
    return ColoredBox(
      color: AppColors.mint,
      child: Center(child: Icon(icon, color: AppColors.moss, size: 32)),
    );
  }
}
