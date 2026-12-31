import '../../../core/utils/json_read.dart';

enum PackageStatus {
  aktif('AKTIF'),
  nonAktif('NON_AKTIF');

  const PackageStatus(this.backendValue);

  final String backendValue;

  static PackageStatus fromBackend(Object? value) {
    return value == PackageStatus.nonAktif.backendValue ? PackageStatus.nonAktif : PackageStatus.aktif;
  }
}

class PackageItem {
  const PackageItem({
    this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.populer,
    required this.harga,
    required this.satuan,
    required this.catatan,
  });

  factory PackageItem.fromJson(Map<String, dynamic> json) {
    return PackageItem(
      id: readStringOrNull(json['id']),
      name: readString(json['name']),
      description: readString(json['description']),
      status: PackageStatus.fromBackend(json['status']),
      populer: readBool(json['populer']),
      harga: readInt(json['harga']),
      satuan: readString(json['satuan']),
      catatan: readString(json['catatan']),
    );
  }

  final String? id;
  final String name;
  final String description;
  final PackageStatus status;
  final bool populer;
  final int harga;
  final String satuan;
  final String catatan;

  String get satuanLabel {
    final unit = satuan.trim();
    return unit.isEmpty || unit.startsWith('/') ? unit : '/ $unit';
  }

  PackageItem copyWith({PackageStatus? status}) => PackageItem(
        id: id,
        name: name,
        description: description,
        status: status ?? this.status,
        populer: populer,
        harga: harga,
        satuan: satuan,
        catatan: catatan,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description,
        'status': status.backendValue,
        'populer': populer,
        'harga': harga,
        'satuan': satuan,
        'catatan': catatan,
      };
}
