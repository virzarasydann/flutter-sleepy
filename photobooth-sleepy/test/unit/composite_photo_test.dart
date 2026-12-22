import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photobooth_sleepy/features/photobooth/domain/composite_photo.dart';
import 'package:photobooth_sleepy/features/templates/domain/slot_config.dart';

const red = (255, 0, 0);
const blue = (0, 0, 255);
const green = (0, 255, 0);
const white = (255, 255, 255);

/// Gambar PNG warna polos, opsional dengan lubang transparan.
Uint8List solidPng(int width, int height, (int, int, int) color, {Rectangle<int>? hole}) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(color.$1, color.$2, color.$3, 255));
  if (hole != null) {
    img.fillRect(
      image,
      x1: hole.left,
      y1: hole.top,
      x2: hole.left + hole.width - 1,
      y2: hole.top + hole.height - 1,
      color: img.ColorRgba8(0, 0, 0, 0),
      // Tanpa ini warna transparan tidak menimpa apa pun.
      alphaBlend: false,
    );
  }
  return img.encodePng(image);
}

SlotConfig rect(int index, double x, double y, double w, double h) =>
    SlotConfig(slotIndex: index, shape: SlotShape.rect, x: x, y: y, width: w, height: h);

SlotConfig circle(int index, double x, double y, double w, double h) =>
    SlotConfig(slotIndex: index, shape: SlotShape.circle, x: x, y: y, width: w, height: h);

img.Image decode(Uint8List bytes) => img.decodeImage(bytes)!;

/// Warna RGB dan alpha satu piksel.
(int, int, int, int) pixel(img.Image image, int x, int y) {
  final p = image.getPixel(x, y);
  return (p.r.toInt(), p.g.toInt(), p.b.toInt(), p.a.toInt());
}

void expectColor(img.Image image, int x, int y, (int, int, int) color) {
  final (r, g, b, a) = pixel(image, x, y);
  expect((r, g, b), color, reason: 'piksel ($x, $y)');
  expect(a, 255, reason: 'piksel ($x, $y) harus tidak transparan');
}

void main() {
  test('PNG hasil berukuran sama dengan background', () {
    final result = composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [rect(1, 5, 5, 10, 10)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: false,
    );

    final image = decode(result);
    expect((image.width, image.height), (40, 60));
  });

  test('piksel di dalam slot rect berasal dari foto, di luar tetap background', () {
    final image = decode(composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [rect(1, 5, 5, 10, 10)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: false,
    ));

    expectColor(image, 10, 10, blue);
    expectColor(image, 6, 6, blue);
    expectColor(image, 2, 2, red);
    expectColor(image, 20, 20, red);
  });

  test('slot circle berisi foto di tengah, sudut kotak slot tetap background', () {
    final image = decode(composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [circle(1, 20, 30, 16, 16)],
      photos: [solidPng(20, 20, green)],
      isOverlay: false,
    ));

    expectColor(image, 28, 38, green);
    expectColor(image, 20, 30, red);
    expectColor(image, 21, 31, red);
    expectColor(image, 35, 45, red);
  });

  test('foto dimasukkan menurut urutan slot', () {
    final image = decode(composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [rect(1, 0, 0, 10, 10), rect(2, 0, 20, 10, 10)],
      photos: [solidPng(10, 10, blue), solidPng(10, 10, green)],
      isOverlay: false,
    ));

    expectColor(image, 5, 5, blue);
    expectColor(image, 5, 25, green);
  });

  test('template isOverlay menggambar background di atas foto', () {
    // Background tanpa lubang menutup foto sepenuhnya.
    final covered = decode(composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [rect(1, 5, 5, 10, 10)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: true,
    ));
    expectColor(covered, 10, 10, red);

    // Foto terlihat lewat lubang transparan.
    final throughHole = decode(composeTemplatePng(
      background: solidPng(40, 60, red, hole: const Rectangle(5, 5, 10, 10)),
      slots: [rect(1, 5, 5, 10, 10)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: true,
    ));
    expectColor(throughHole, 10, 10, blue);
    expectColor(throughHole, 20, 20, red);
  });

  test('template bukan overlay menggambar foto di atas background', () {
    final image = decode(composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [rect(1, 5, 5, 10, 10)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: false,
    ));

    expectColor(image, 10, 10, blue);
  });

  test('foto dipotong mode cover, bagian tengah yang dipakai', () {
    // Foto 30x10: sepertiga kiri dan kanan hitam, tengah putih. Slot persegi
    // mengambil potongan tengah 10x10, jadi seluruh slot putih.
    final photo = img.Image(width: 30, height: 10, numChannels: 4);
    img.fill(photo, color: img.ColorRgba8(0, 0, 0, 255));
    img.fillRect(photo, x1: 10, y1: 0, x2: 19, y2: 9, color: img.ColorRgba8(255, 255, 255, 255));

    final image = decode(composeTemplatePng(
      background: solidPng(40, 60, red),
      slots: [rect(1, 10, 10, 20, 20)],
      photos: [img.encodePng(photo)],
      isOverlay: false,
    ));

    expectColor(image, 20, 20, white);
    expectColor(image, 12, 12, white);
    expectColor(image, 27, 27, white);
  });

  test('template overlay melebarkan foto sedikit agar tepi lubang tidak bercelah', () {
    // Lebar slot 20: tambahan max(2, 1% x 20) = 2 piksel tiap sisi, sama seperti web.
    final transparent = solidPng(40, 60, red, hole: const Rectangle(0, 0, 40, 60));
    final overlay = decode(composeTemplatePng(
      background: transparent,
      slots: [rect(1, 10, 10, 20, 20)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: true,
    ));
    expectColor(overlay, 9, 9, blue);
    expectColor(overlay, 30, 30, blue);
    expect(pixel(overlay, 7, 7).$4, 0);

    final normal = decode(composeTemplatePng(
      background: transparent,
      slots: [rect(1, 10, 10, 20, 20)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: false,
    ));
    expect(pixel(normal, 9, 9).$4, 0);
  });

  test('jumlah foto harus sama dengan jumlah slot', () {
    expect(
      () => composeTemplatePng(
        background: solidPng(40, 60, red),
        slots: [rect(1, 0, 0, 10, 10), rect(2, 0, 20, 10, 10)],
        photos: [solidPng(10, 10, blue)],
        isOverlay: false,
      ),
      throwsArgumentError,
    );
  });

  test('JPG share berlatar putih dan berukuran sama', () {
    final png = composeTemplatePng(
      background: solidPng(40, 60, red, hole: const Rectangle(0, 50, 40, 10)),
      slots: [rect(1, 5, 5, 10, 10)],
      photos: [solidPng(20, 20, blue)],
      isOverlay: false,
    );
    final jpg = encodeShareJpeg(png);

    final image = img.decodeJpg(jpg)!;
    expect((image.width, image.height), (40, 60));
    final (r, g, b, _) = pixel(image, 20, 55);
    // JPEG tidak persis, cukup mendekati putih.
    expect(r > 230 && g > 230 && b > 230, isTrue, reason: 'area transparan menjadi putih');
  });
}
