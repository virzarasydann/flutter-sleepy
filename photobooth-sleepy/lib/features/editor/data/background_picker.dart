import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Batas ukuran file background, sama dengan editor web (50 MB).
const maxBackgroundBytes = 50 * 1024 * 1024;

/// Gambar bingkai yang dipilih dari galeri HP.
class PickedBackground {
  const PickedBackground({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

/// Gagal memilih gambar, dengan pesan siap tampil.
class BackgroundPickFailure implements Exception {
  const BackgroundPickFailure(this.message);

  final String message;

  @override
  String toString() => 'BackgroundPickFailure: $message';
}

/// Membuka galeri HP untuk memilih gambar bingkai. Null bila user membatalkan.
///
/// Gambar diambil apa adanya tanpa kompres, supaya PNG transparan tetap transparan.
/// Di Android memakai Photo Picker sistem, jadi tidak perlu izin penyimpanan.
final backgroundPickerProvider = Provider<Future<PickedBackground?> Function()>((ref) {
  final picker = ImagePicker();
  return () async {
    final file = await picker.pickImage(source: ImageSource.gallery, requestFullMetadata: false);
    if (file == null) return null;
    if (await file.length() > maxBackgroundBytes) {
      throw const BackgroundPickFailure('Ukuran file gambar melebihi batas 50 MB. Perkecil ukuran file lalu pilih ulang.');
    }
    return PickedBackground(bytes: await file.readAsBytes(), filename: file.name);
  };
});
