import '../models/package_item.dart';

const demoPackages = [
  PackageItem(
    id: 'demo-paket-1',
    name: 'Paket Basic',
    description: 'Cocok untuk mulai usaha photobooth. Sesi foto tanpa batas, pilihan template siap pakai, '
        'dan bagikan hasil lewat QR.',
    status: PackageStatus.aktif,
    populer: false,
    harga: 500000,
    satuan: '/ bulan',
    catatan: 'Untuk 1 perangkat',
  ),
  PackageItem(
    id: 'demo-paket-2',
    name: 'Paket Pro',
    description: 'Semua isi Paket Basic, ditambah template custom sesuai acara, galeri foto online, '
        'dan unduh hasil kualitas asli.',
    status: PackageStatus.aktif,
    populer: true,
    harga: 800000,
    satuan: '/ bulan',
    catatan: 'Untuk 2 perangkat',
  ),
  PackageItem(
    id: 'demo-paket-3',
    name: 'Paket Bisnis',
    description: 'Semua isi Paket Pro, ditambah logo brand di hasil foto, kelola beberapa akun admin, '
        'dan prioritas bantuan.',
    status: PackageStatus.aktif,
    populer: false,
    harga: 1500000,
    satuan: '/ bulan',
    catatan: 'Untuk 5 perangkat',
  ),
];
