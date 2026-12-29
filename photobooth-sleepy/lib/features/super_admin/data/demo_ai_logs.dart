import '../domain/ai_log.dart';

// nama contoh
const demoUserNames = {
  'demo-1': 'Rina (contoh)',
  'demo-2': 'Budi (contoh)',
  'demo-3': 'Sari (contoh)',
};

// data contoh
final demoAiLogs = [
  AiLog(
    id: 'demo-log-1',
    userId: 'demo-1',
    prompt: 'Gimana cara mulai foto di photobooth?',
    responses: 'Buka menu Photobooth, pilih template, izinkan kamera, lalu tekan tombol ambil foto.',
    createdAt: DateTime(2026, 12, 28, 19, 45),
  ),
  AiLog(
    id: 'demo-log-2',
    userId: 'demo-2',
    prompt: 'Foto saya blur, bisa diulang?',
    responses: 'Bisa. Pilih foto yang ingin diulang, lalu ambil lagi sebelum lanjut ke halaman hasil.',
    createdAt: DateTime(2026, 12, 28, 16, 10),
  ),
  AiLog(
    id: 'demo-log-3',
    userId: 'demo-3',
    prompt: 'Di mana saya bisa lihat foto yang sudah disimpan?',
    responses: 'Foto yang disimpan ke akun ada di menu Galeri. Ketuk salah satu foto untuk melihat atau menghapusnya.',
    createdAt: DateTime(2026, 12, 27, 20, 30),
  ),
  AiLog(
    id: 'demo-log-4',
    userId: 'demo-1',
    prompt: 'Cara bagikan hasil foto ke teman?',
    responses: 'Di halaman hasil, buat kode QR lalu minta temanmu memindainya.',
    createdAt: DateTime(2026, 12, 26, 13, 5),
  ),
];
