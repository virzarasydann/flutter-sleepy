import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Jenis area yang ditemukan: putih terang atau transparan.
enum SlotDetectMode { white, transparent }

/// Alasan klik tidak menghasilkan slot, sama dengan `reason` di `slotRegionDetect.js` web.
enum SlotDetectFailure { outOfBounds, notLight, tooSmall, tooLarge }

/// Kotak pembatas hasil deteksi, dalam piksel gambar yang dideteksi.
@immutable
class SlotRect {
  const SlotRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.mode,
  });

  final int x;
  final int y;
  final int width;
  final int height;
  final SlotDetectMode mode;

  @override
  bool operator ==(Object other) =>
      other is SlotRect &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height &&
      other.mode == mode;

  @override
  int get hashCode => Object.hash(x, y, width, height, mode);

  @override
  String toString() => 'SlotRect($x,$y ${width}x$height ${mode.name})';
}

/// Hasil deteksi: [rect] bila berhasil, selain itu [failure].
@immutable
class SlotDetection {
  const SlotDetection.found(SlotRect this.rect) : failure = null;

  const SlotDetection.failed(SlotDetectFailure this.failure) : rect = null;

  final SlotRect? rect;
  final SlotDetectFailure? failure;
}

/// Kotak pembatas area putih atau transparan yang diklik, atau null bila ditolak.
///
/// [pixels] berisi RGBA 8 bit per kanal, baris demi baris.
SlotRect? detectLightOrTransparentBox(Uint8List pixels, int width, int height, double clickX, double clickY) {
  return detectSlotRegion(pixels, width, height, clickX, clickY).rect;
}

/// Porting persis `slotRegionDetect.js` web, termasuk alasan penolakannya.
///
/// Titik klik harus transparan (alpha di bawah 40) atau putih terang (RGB 220 ke atas).
/// Dari situ flood fill 4 arah mengumpulkan piksel sejenis: sesama transparan, atau
/// putih 215 ke atas yang tiap kanalnya berbeda paling banyak 35 dari piksel yang diklik.
SlotDetection detectSlotRegion(Uint8List pixels, int width, int height, double clickX, double clickY) {
  final startX = clickX.floor();
  final startY = clickY.floor();
  if (startX < 0 || startY < 0 || startX >= width || startY >= height) {
    return const SlotDetection.failed(SlotDetectFailure.outOfBounds);
  }

  final start = (startY * width + startX) * 4;
  final r0 = pixels[start];
  final g0 = pixels[start + 1];
  final b0 = pixels[start + 2];
  final transparent = pixels[start + 3] < 40;
  if (!transparent && !(r0 >= 220 && g0 >= 220 && b0 >= 220)) {
    return const SlotDetection.failed(SlotDetectFailure.notLight);
  }

  bool matches(int offset) {
    final alpha = pixels[offset + 3];
    if (transparent) return alpha < 40;
    if (alpha < 40) return false;
    final r = pixels[offset];
    final g = pixels[offset + 1];
    final b = pixels[offset + 2];
    return r >= 215 &&
        g >= 215 &&
        b >= 215 &&
        (r - r0).abs() <= 35 &&
        (g - g0).abs() <= 35 &&
        (b - b0).abs() <= 35;
  }

  // Antrean BFS berupa indeks piksel; setiap piksel paling banyak masuk sekali.
  final visited = Uint8List(width * height);
  final queue = Int32List(width * height);
  var head = 0;
  var tail = 0;
  final first = startY * width + startX;
  visited[first] = 1;
  queue[tail++] = first;

  var minX = startX, maxX = startX, minY = startY, maxY = startY;

  void visit(int index) {
    if (visited[index] == 1 || !matches(index * 4)) return;
    visited[index] = 1;
    queue[tail++] = index;
  }

  while (head < tail) {
    final index = queue[head++];
    final x = index % width;
    final y = index ~/ width;
    if (x < minX) minX = x;
    if (x > maxX) maxX = x;
    if (y < minY) minY = y;
    if (y > maxY) maxY = y;

    if (x > 0) visit(index - 1);
    if (x < width - 1) visit(index + 1);
    if (y > 0) visit(index - width);
    if (y < height - 1) visit(index + width);
  }

  final boxWidth = maxX - minX + 1;
  final boxHeight = maxY - minY + 1;
  if (boxWidth < 8 || boxHeight < 8) return const SlotDetection.failed(SlotDetectFailure.tooSmall);
  // Sama seperti web: baru ditolak bila lebar DAN tinggi menutupi 90 persen gambar.
  if (boxWidth >= width * 0.9 && boxHeight >= height * 0.9) {
    return const SlotDetection.failed(SlotDetectFailure.tooLarge);
  }
  return SlotDetection.found(SlotRect(
    x: minX,
    y: minY,
    width: boxWidth,
    height: boxHeight,
    mode: transparent ? SlotDetectMode.transparent : SlotDetectMode.white,
  ));
}

/// Piksel gambar background yang siap dideteksi.
///
/// Gambar besar diperkecil sampai sisi terpanjang 1024 piksel, sama seperti web,
/// supaya flood fill tetap cepat. Klik dan hasil deteksi selalu dalam piksel asli.
@immutable
class SlotDetectionImage {
  const SlotDetectionImage({
    required this.pixels,
    required this.width,
    required this.height,
    required this.originalWidth,
    required this.originalHeight,
    required this.scale,
  });

  /// Decode gambar (PNG, JPG, WebP, dan format lain yang dikenal package image).
  /// Melempar [FormatException] bila byte bukan gambar.
  factory SlotDetectionImage.decode(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null || decoded.width == 0 || decoded.height == 0) {
      throw const FormatException('Gambar tidak dapat dibaca.');
    }
    final originalWidth = decoded.width;
    final originalHeight = decoded.height;
    final scale = math.min(1.0, maxDetectSide / math.max(originalWidth, originalHeight));

    var image = decoded;
    if (scale < 1) {
      image = img.copyResize(
        decoded,
        width: math.max(1, (originalWidth * scale).round()),
        height: math.max(1, (originalHeight * scale).round()),
        interpolation: img.Interpolation.linear,
      );
    }
    // Selalu RGBA 8 bit, apa pun format aslinya (palet, abu-abu, tanpa alpha).
    // Jangan isi parameter alpha: itu menimpa alpha yang ada dan menghapus lubang transparan.
    final rgba = image.convert(format: img.Format.uint8, numChannels: 4);
    return SlotDetectionImage(
      pixels: rgba.getBytes(order: img.ChannelOrder.rgba),
      width: rgba.width,
      height: rgba.height,
      originalWidth: originalWidth,
      originalHeight: originalHeight,
      scale: scale,
    );
  }

  static const maxDetectSide = 1024;

  /// Ukuran slot minimal hasil deteksi, sama seperti web.
  static const minSlotSide = 30;

  final Uint8List pixels;
  final int width;
  final int height;
  final int originalWidth;
  final int originalHeight;

  /// Faktor perkecil: piksel deteksi = piksel asli x [scale].
  final double scale;

  /// Deteksi dari titik klik dalam piksel asli. Hasil dalam piksel asli, dibulatkan,
  /// minimal 30 piksel per sisi.
  SlotDetection detect(double originalX, double originalY) {
    final result = detectSlotRegion(pixels, width, height, originalX * scale, originalY * scale);
    final rect = result.rect;
    if (rect == null) return result;
    return SlotDetection.found(SlotRect(
      x: math.max(0, (rect.x / scale).round()),
      y: math.max(0, (rect.y / scale).round()),
      width: math.max(minSlotSide, (rect.width / scale).round()),
      height: math.max(minSlotSide, (rect.height / scale).round()),
      mode: rect.mode,
    ));
  }
}

/// Decode gambar untuk deteksi di isolate, supaya UI tidak tersendat.
Future<SlotDetectionImage> decodeDetectionImage(Uint8List bytes) {
  return compute(SlotDetectionImage.decode, bytes);
}

/// Deteksi slot di isolate. Gambar sudah diperkecil, jadi salinan pikselnya kecil.
Future<SlotDetection> detectSlotInBackground(SlotDetectionImage image, double originalX, double originalY) {
  return compute(_detectJob, (image, originalX, originalY));
}

SlotDetection _detectJob((SlotDetectionImage, double, double) job) => job.$1.detect(job.$2, job.$3);
