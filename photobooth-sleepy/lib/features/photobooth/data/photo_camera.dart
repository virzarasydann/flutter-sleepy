import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CameraLens { front, back }

enum CameraFailureKind { permissionDenied, noCamera, other }

class CameraFailure implements Exception {
  const CameraFailure(this.kind, this.message);

  final CameraFailureKind kind;
  final String message;

  @override
  String toString() => 'CameraFailure($kind): $message';
}

abstract class PhotoCamera {
  Future<List<CameraLens>> availableLenses();

  Future<void> open(CameraLens lens);

  double get previewAspectRatio;

  Widget buildPreview();

  Future<Uint8List> takePicture();

  Future<void> close();
}

final photoCameraFactoryProvider = Provider<PhotoCamera Function()>((ref) => DevicePhotoCamera.new);

class DevicePhotoCamera implements PhotoCamera {
  List<CameraDescription>? _cameras;
  CameraController? _controller;

  @override
  Future<List<CameraLens>> availableLenses() async {
    final lenses = {for (final camera in await _list()) _lensOf(camera)};
    return [for (final lens in CameraLens.values) if (lenses.contains(lens)) lens];
  }

  @override
  Future<void> open(CameraLens lens) async {
    await close();
    final cameras = await _list();
    if (cameras.isEmpty) {
      throw const CameraFailure(CameraFailureKind.noCamera, 'Kamera tidak ditemukan di perangkat ini.');
    }
    final description = cameras.firstWhere((camera) => _lensOf(camera) == lens, orElse: () => cameras.first);
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await controller.initialize();
    } on CameraException catch (error) {
      await controller.dispose();
      throw _failureFrom(error);
    }
    await _lockPortrait(controller);
    _controller = controller;
  }

  // Browser desktop menolak kunci orientasi di luar layar penuh; abaikan agar pratinjau tetap aktif.
  static Future<void> _lockPortrait(CameraController controller) async {
    try {
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
    } catch (error) {
      debugPrint('Orientasi kamera tidak bisa dikunci: $error');
    }
  }

  @override
  double get previewAspectRatio {
    final size = _controller?.value.previewSize;
    // previewSize dilaporkan dalam posisi landscape, jadi dibalik untuk HP tegak.
    if (size == null || size.isEmpty) return 3 / 4;
    return size.height / size.width;
  }

  @override
  Widget buildPreview() => CameraPreview(_controller!);

  @override
  Future<Uint8List> takePicture() async {
    final controller = _controller;
    if (controller == null) throw const CameraFailure(CameraFailureKind.other, 'Kamera belum siap.');
    try {
      final file = await controller.takePicture();
      return await file.readAsBytes();
    } on CameraException catch (error) {
      throw _failureFrom(error);
    }
  }

  @override
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }

  Future<List<CameraDescription>> _list() async {
    try {
      return _cameras ??= await availableCameras();
    } on CameraException catch (error) {
      throw _failureFrom(error);
    }
  }

  static CameraLens _lensOf(CameraDescription camera) {
    return camera.lensDirection == CameraLensDirection.front ? CameraLens.front : CameraLens.back;
  }

  static CameraFailure _failureFrom(CameraException error) {
    final code = error.code;
    if (code.startsWith('CameraAccessDenied') || code == 'CameraAccessRestricted') {
      return const CameraFailure(
        CameraFailureKind.permissionDenied,
        'Izin kamera belum diberikan.',
      );
    }
    return CameraFailure(CameraFailureKind.other, 'Kamera tidak dapat dibuka (${error.code}).');
  }
}
