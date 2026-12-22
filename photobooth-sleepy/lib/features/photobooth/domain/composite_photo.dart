import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

import '../../templates/domain/slot_config.dart';

/// Batas ukuran JPG share, sama dengan web (5 MB).
const shareJpegMaxBytes = 5 * 1024 * 1024;

/// Kualitas JPG yang dicoba berurutan sampai ukurannya muat, sama dengan web.
const shareJpegQualities = [86, 76, 66];

/// File hasil photobooth: PNG ukuran asli template dan JPG untuk share QR.
class ResultFiles {
  const ResultFiles({required this.png, required this.jpg, required this.width, required this.height});

  final Uint8List png;
  final Uint8List jpg;
  final int width;
  final int height;
}

/// Menggabungkan foto ke template di isolate terpisah supaya UI tidak membeku,
/// lalu menghasilkan PNG asli dan JPG share sekaligus.
Future<ResultFiles> composeResultFiles({
  required Uint8List background,
  required List<SlotConfig> slots,
  required List<Uint8List> photos,
  required bool isOverlay,
}) {
  return compute(_composeJob, (background, slots, photos, isOverlay));
}

ResultFiles _composeJob((Uint8List, List<SlotConfig>, List<Uint8List>, bool) job) {
  final canvas = _compose(background: job.$1, slots: job.$2, photos: job.$3, isOverlay: job.$4);
  return ResultFiles(
    png: img.encodePng(canvas),
    jpg: _encodeJpeg(canvas),
    width: canvas.width,
    height: canvas.height,
  );
}

/// PNG hasil composite pada ukuran piksel asli background. Versi sinkron, untuk test.
Uint8List composeTemplatePng({
  required Uint8List background,
  required List<SlotConfig> slots,
  required List<Uint8List> photos,
  required bool isOverlay,
}) {
  return img.encodePng(_compose(background: background, slots: slots, photos: photos, isOverlay: isOverlay));
}

/// JPG untuk share dari PNG hasil: area transparan menjadi putih, seperti web.
Uint8List encodeShareJpeg(Uint8List png) {
  final image = img.decodeImage(png);
  if (image == null) throw ArgumentError('PNG hasil tidak bisa dibaca');
  return _encodeJpeg(image);
}

img.Image _compose({
  required Uint8List background,
  required List<SlotConfig> slots,
  required List<Uint8List> photos,
  required bool isOverlay,
}) {
  if (photos.length != slots.length) {
    throw ArgumentError('Jumlah foto (${photos.length}) harus sama dengan jumlah slot (${slots.length})');
  }
  final decodedBackground = img.decodeImage(background);
  if (decodedBackground == null) throw ArgumentError('Background template tidak bisa dibaca');
  final bg = _rgba(decodedBackground);

  // Urutan gambar sama dengan web: bukan overlay berarti background di bawah foto,
  // overlay berarti background (dengan lubang transparan) digambar terakhir di atas foto.
  final canvas = isOverlay ? img.Image(width: bg.width, height: bg.height, numChannels: 4) : bg.clone();

  for (var i = 0; i < slots.length; i++) {
    final decoded = img.decodeImage(photos[i]);
    if (decoded == null) throw ArgumentError('Foto slot ${slots[i].slotIndex} tidak bisa dibaca');
    // Foto kamera bisa membawa rotasi EXIF; diterapkan dulu supaya tidak miring.
    _drawPhoto(canvas, _rgba(img.bakeOrientation(decoded)), slots[i], isOverlay);
  }

  if (isOverlay) _drawOver(canvas, bg, 0, 0);
  return canvas;
}

void _drawPhoto(img.Image canvas, img.Image photo, SlotConfig slot, bool isOverlay) {
  // Template overlay: foto dilebarkan sedikit agar tepi lubang transparan tidak bercelah.
  final bleed = isOverlay ? math.max(2, (slot.width * 0.01).round()) : 0;
  final left = (slot.x - bleed).round();
  final top = (slot.y - bleed).round();
  final width = (slot.width + bleed * 2).round();
  final height = (slot.height + bleed * 2).round();
  if (width <= 0 || height <= 0) return;

  final fitted = img.copyResize(
    _coverCrop(photo, width / height),
    width: width,
    height: height,
    interpolation: img.Interpolation.linear,
  );

  if (slot.shape == SlotShape.rect) {
    _drawOver(canvas, fitted, left, top);
    return;
  }

  // Lingkaran berpusat di tengah slot, jari-jari setengah sisi terpendek.
  final centerX = slot.x + slot.width / 2;
  final centerY = slot.y + slot.height / 2;
  final radius = math.min(slot.width, slot.height) / 2 + bleed;
  _drawOver(canvas, fitted, left, top, coverage: (x, y) {
    final dx = x + 0.5 - centerX;
    final dy = y + 0.5 - centerY;
    // Tepi lingkaran dihaluskan satu piksel.
    return (radius - math.sqrt(dx * dx + dy * dy) + 0.5).clamp(0.0, 1.0);
  });
}

/// Potong bagian tengah foto supaya rasionya sama dengan slot (mode cover).
img.Image _coverCrop(img.Image photo, double targetRatio) {
  final ratio = photo.width / photo.height;
  if ((ratio - targetRatio).abs() < 1e-6) return photo;
  if (ratio > targetRatio) {
    final cropWidth = math.max(1, (photo.height * targetRatio).round());
    return img.copyCrop(photo, x: (photo.width - cropWidth) ~/ 2, y: 0, width: cropWidth, height: photo.height);
  }
  final cropHeight = math.max(1, (photo.width / targetRatio).round());
  return img.copyCrop(photo, x: 0, y: (photo.height - cropHeight) ~/ 2, width: photo.width, height: cropHeight);
}

/// Menggambar [source] di atas [canvas] (alpha "source-over") pada posisi kiri atas
/// [left], [top]. [coverage] opsional memberi bobot 0..1 per piksel canvas, untuk clip lingkaran.
void _drawOver(
  img.Image canvas,
  img.Image source,
  int left,
  int top, {
  double Function(int x, int y)? coverage,
}) {
  final startX = math.max(0, left);
  final startY = math.max(0, top);
  final endX = math.min(canvas.width, left + source.width);
  final endY = math.min(canvas.height, top + source.height);

  for (var y = startY; y < endY; y++) {
    for (var x = startX; x < endX; x++) {
      final src = source.getPixel(x - left, y - top);
      final cover = coverage == null ? 1.0 : coverage(x, y);
      final srcAlpha = src.a / 255 * cover;
      if (srcAlpha <= 0) continue;

      final dst = canvas.getPixel(x, y);
      final dstAlpha = dst.a / 255;
      final outAlpha = srcAlpha + dstAlpha * (1 - srcAlpha);
      double blend(num s, num d) => (s * srcAlpha + d * dstAlpha * (1 - srcAlpha)) / outAlpha;

      canvas.setPixelRgba(
        x,
        y,
        blend(src.r, dst.r).round(),
        blend(src.g, dst.g).round(),
        blend(src.b, dst.b).round(),
        (outAlpha * 255).round(),
      );
    }
  }
}

Uint8List _encodeJpeg(img.Image image) {
  final flattened = img.Image(width: image.width, height: image.height, numChannels: 4);
  img.fill(flattened, color: img.ColorRgba8(255, 255, 255, 255));
  _drawOver(flattened, image, 0, 0);
  final rgb = flattened.convert(numChannels: 3);

  late Uint8List jpg;
  for (final quality in shareJpegQualities) {
    jpg = img.encodeJpg(rgb, quality: quality);
    if (jpg.length <= shareJpegMaxBytes) break;
  }
  return jpg;
}

/// Semua gambar disamakan ke RGBA 8-bit supaya perhitungan alpha seragam.
img.Image _rgba(img.Image image) {
  if (image.numChannels == 4 && image.format == img.Format.uint8 && !image.hasPalette) return image;
  return image.convert(format: img.Format.uint8, numChannels: 4, alpha: 255);
}
