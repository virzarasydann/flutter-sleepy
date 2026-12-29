import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:photobooth_sleepy/features/photobooth/repositories/photo_camera.dart';

/// Kamera palsu: langsung siap, setiap jepretan menghasilkan byte berbeda.
class FakePhotoCamera implements PhotoCamera {
  List<CameraLens> lenses = const [CameraLens.front, CameraLens.back];
  CameraFailure? openError;
  final opened = <CameraLens>[];
  int shots = 0;
  int closeCount = 0;

  @override
  Future<List<CameraLens>> availableLenses() async => lenses;

  @override
  Future<void> open(CameraLens lens) async {
    if (openError != null) throw openError!;
    opened.add(lens);
  }

  @override
  double get previewAspectRatio => 3 / 4;

  @override
  Widget buildPreview() => const ColoredBox(key: Key('fake-camera-preview'), color: Colors.black);

  @override
  Future<Uint8List> takePicture() async => Uint8List.fromList([++shots]);

  @override
  Future<void> close() async => closeCount++;
}
