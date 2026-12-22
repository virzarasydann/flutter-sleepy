import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photobooth_sleepy/features/editor/domain/slot_region_detect.dart';

/// Gambar RGBA buatan di memori. Seluruhnya [fill], lalu kotak-kotak di [boxes] diwarnai.
Uint8List canvas(
  int width,
  int height, {
  List<int> fill = const [40, 90, 60, 255],
  List<(int x, int y, int w, int h, List<int> rgba)> boxes = const [],
}) {
  final pixels = Uint8List(width * height * 4);
  void paint(int x, int y, List<int> rgba) {
    final i = (y * width + x) * 4;
    pixels.setRange(i, i + 4, rgba);
  }

  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      paint(x, y, fill);
    }
  }
  for (final (bx, by, bw, bh, rgba) in boxes) {
    for (var y = by; y < by + bh; y++) {
      for (var x = bx; x < bx + bw; x++) {
        paint(x, y, rgba);
      }
    }
  }
  return pixels;
}

const white = [255, 255, 255, 255];
const clear = [0, 0, 0, 0];

void main() {
  group('detectLightOrTransparentBox', () {
    test('klik di kotak putih menghasilkan kotak pembatas yang tepat', () {
      final pixels = canvas(100, 80, boxes: [(10, 12, 30, 20, white)]);

      final rect = detectLightOrTransparentBox(pixels, 100, 80, 25, 20);

      expect(rect, const SlotRect(x: 10, y: 12, width: 30, height: 20, mode: SlotDetectMode.white));
    });

    test('putih yang sedikit berbeda (toleransi 35) tetap satu area', () {
      final pixels = canvas(100, 80, boxes: [
        (10, 10, 20, 20, white),
        (30, 10, 20, 20, [225, 230, 228, 255]),
      ]);

      final rect = detectLightOrTransparentBox(pixels, 100, 80, 15, 15);

      expect(rect, const SlotRect(x: 10, y: 10, width: 40, height: 20, mode: SlotDetectMode.white));
    });

    test('klik di area transparan menghasilkan kotak yang tepat', () {
      final pixels = canvas(120, 90, boxes: [(50, 5, 40, 60, clear)]);

      final rect = detectLightOrTransparentBox(pixels, 120, 90, 70.6, 30.2);

      expect(rect, const SlotRect(x: 50, y: 5, width: 40, height: 60, mode: SlotDetectMode.transparent));
    });

    test('area transparan berhenti di piksel putih, area putih berhenti di piksel transparan', () {
      final pixels = canvas(100, 60, boxes: [
        (10, 10, 20, 20, clear),
        (30, 10, 20, 20, white),
      ]);

      expect(detectLightOrTransparentBox(pixels, 100, 60, 12, 12)?.width, 20);
      expect(detectLightOrTransparentBox(pixels, 100, 60, 40, 12)?.x, 30);
    });

    test('flood fill 4 arah: kotak yang hanya bersentuhan sudut tidak ikut', () {
      final pixels = canvas(60, 60, boxes: [
        (5, 5, 10, 10, white),
        (15, 15, 10, 10, white),
      ]);

      final rect = detectLightOrTransparentBox(pixels, 60, 60, 6, 6);

      expect(rect, const SlotRect(x: 5, y: 5, width: 10, height: 10, mode: SlotDetectMode.white));
    });

    test('klik di area berwarna ditolak', () {
      final pixels = canvas(100, 80, boxes: [(10, 10, 30, 30, [210, 230, 240, 255])]);

      final result = detectSlotRegion(pixels, 100, 80, 20, 20);

      expect(result.rect, isNull);
      expect(result.failure, SlotDetectFailure.notLight);
      expect(detectSlotRegion(pixels, 100, 80, 60, 60).failure, SlotDetectFailure.notLight);
    });

    test('kotak lebih kecil dari 8x8 ditolak', () {
      final pixels = canvas(100, 80, boxes: [
        (10, 10, 7, 30, white),
        (40, 10, 30, 7, clear),
        (10, 50, 8, 8, white),
      ]);

      expect(detectSlotRegion(pixels, 100, 80, 12, 12).failure, SlotDetectFailure.tooSmall);
      expect(detectSlotRegion(pixels, 100, 80, 45, 12).failure, SlotDetectFailure.tooSmall);
      // Tepat 8x8 masih diterima.
      expect(detectSlotRegion(pixels, 100, 80, 12, 52).rect?.width, 8);
    });

    test('area putih yang menutupi hampir seluruh gambar ditolak', () {
      final pixels = canvas(100, 100, fill: white, boxes: [(40, 40, 5, 5, [0, 0, 0, 255])]);

      expect(detectSlotRegion(pixels, 100, 100, 2, 2).failure, SlotDetectFailure.tooLarge);
    });

    test('area lebar penuh tapi tidak setinggi gambar tetap diterima, sama seperti web', () {
      final pixels = canvas(100, 100, boxes: [(0, 20, 100, 30, white)]);

      final rect = detectLightOrTransparentBox(pixels, 100, 100, 50, 30);

      expect(rect, const SlotRect(x: 0, y: 20, width: 100, height: 30, mode: SlotDetectMode.white));
    });

    test('klik di luar gambar ditolak', () {
      final pixels = canvas(50, 40, fill: white);

      expect(detectSlotRegion(pixels, 50, 40, -1, 10).failure, SlotDetectFailure.outOfBounds);
      expect(detectSlotRegion(pixels, 50, 40, 10, -0.5).failure, SlotDetectFailure.outOfBounds);
      expect(detectSlotRegion(pixels, 50, 40, 50, 10).failure, SlotDetectFailure.outOfBounds);
      expect(detectSlotRegion(pixels, 50, 40, 10, 40).failure, SlotDetectFailure.outOfBounds);
      expect(detectLightOrTransparentBox(pixels, 50, 40, 60, 60), isNull);
    });
  });

  group('SlotDetectionImage', () {
    Uint8List png(int width, int height, List<(int, int, int, int)> whiteBoxes) {
      final image = img.Image(width: width, height: height, numChannels: 4);
      img.fill(image, color: img.ColorRgba8(30, 70, 50, 255));
      for (final (x, y, w, h) in whiteBoxes) {
        img.fillRect(image, x1: x, y1: y, x2: x + w - 1, y2: y + h - 1, color: img.ColorRgba8(255, 255, 255, 255));
      }
      return img.encodePng(image);
    }

    test('gambar kecil dipakai apa adanya', () {
      final image = SlotDetectionImage.decode(png(200, 300, [(20, 30, 100, 120)]));

      expect(image.originalWidth, 200);
      expect(image.originalHeight, 300);
      expect(image.scale, 1);
      expect(
        image.detect(50, 60).rect,
        const SlotRect(x: 20, y: 30, width: 100, height: 120, mode: SlotDetectMode.white),
      );
    });

    test('gambar besar diperkecil ke 1024 dan hasilnya kembali ke piksel asli', () {
      final image = SlotDetectionImage.decode(png(2048, 1024, [(200, 100, 600, 400)]));

      expect(image.scale, 0.5);
      expect(image.width, 1024);
      expect(image.height, 512);

      final rect = image.detect(500, 300).rect!;
      // Tepi kotak bisa bergeser satu piksel kecil karena interpolasi saat diperkecil.
      expect(rect.x, closeTo(200, 2));
      expect(rect.y, closeTo(100, 2));
      expect(rect.width, closeTo(600, 4));
      expect(rect.height, closeTo(400, 4));
    });

    test('lubang transparan pada PNG tetap transparan setelah decode', () {
      final image = img.Image(width: 200, height: 300, numChannels: 4);
      img.fill(image, color: img.ColorRgba8(30, 70, 50, 255));
      img.fillRect(image, x1: 40, y1: 60, x2: 139, y2: 179, color: img.ColorRgba8(0, 0, 0, 0), alphaBlend: false);

      final detection = SlotDetectionImage.decode(img.encodePng(image));

      expect(
        detection.detect(90, 100).rect,
        const SlotRect(x: 40, y: 60, width: 100, height: 120, mode: SlotDetectMode.transparent),
      );
    });

    test('JPG tanpa alpha tetap bisa dideteksi sebagai putih', () {
      final image = img.Image(width: 200, height: 300);
      img.fill(image, color: img.ColorRgb8(30, 70, 50));
      img.fillRect(image, x1: 40, y1: 60, x2: 139, y2: 179, color: img.ColorRgb8(255, 255, 255));

      final rect = SlotDetectionImage.decode(img.encodeJpg(image, quality: 95)).detect(90, 100).rect!;

      // Kompresi JPG membuat tepi kotak sedikit kabur.
      expect(rect.mode, SlotDetectMode.white);
      expect(rect.x, closeTo(40, 2));
      expect(rect.width, closeTo(100, 4));
    });

    test('hasil diperbesar minimal 30 piksel, sama seperti web', () {
      final image = SlotDetectionImage.decode(png(100, 100, [(10, 10, 12, 20)]));

      final rect = image.detect(15, 15).rect!;

      expect(rect.width, 30);
      expect(rect.height, 30);
    });

    test('byte yang bukan gambar ditolak dengan FormatException', () {
      expect(() => SlotDetectionImage.decode(Uint8List.fromList([1, 2, 3])), throwsFormatException);
    });
  });
}
