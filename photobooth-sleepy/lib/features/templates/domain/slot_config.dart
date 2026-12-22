import '../../../core/utils/json_read.dart';

enum SlotShape { rect, circle }

/// Satu slot foto pada template. Koordinat selalu piksel asli gambar background,
/// bukan piksel layar; layar hanya mengalikan dengan faktor skala saat menggambar.
class SlotConfig {
  const SlotConfig({
    required this.slotIndex,
    required this.shape,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory SlotConfig.fromJson(Map<String, dynamic> json, {int fallbackIndex = 1}) {
    return SlotConfig(
      slotIndex: readInt(json['slotIndex'], fallbackIndex),
      // Sama seperti web: selain "circle" dianggap persegi.
      shape: json['shape'] == 'circle' ? SlotShape.circle : SlotShape.rect,
      x: readDouble(json['x']),
      y: readDouble(json['y']),
      width: readDouble(json['width']),
      height: readDouble(json['height']),
    );
  }

  final int slotIndex;
  final SlotShape shape;
  final double x;
  final double y;
  final double width;
  final double height;

  Map<String, dynamic> toJson() => {
        'slotIndex': slotIndex,
        'shape': shape.name,
        'x': _compact(x),
        'y': _compact(y),
        'width': _compact(width),
        'height': _compact(height),
      };

  // 120.0 dikirim sebagai 120 supaya JSON tersimpan sama seperti buatan web.
  static num _compact(double value) => value == value.roundToDouble() ? value.toInt() : value;

  @override
  bool operator ==(Object other) =>
      other is SlotConfig &&
      other.slotIndex == slotIndex &&
      other.shape == shape &&
      other.x == x &&
      other.y == y &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(slotIndex, shape, x, y, width, height);

  @override
  String toString() => 'SlotConfig(#$slotIndex ${shape.name} $x,$y ${width}x$height)';
}
