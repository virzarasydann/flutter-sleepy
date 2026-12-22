/// Format angka dan tanggal untuk tampilan berbahasa Indonesia.
/// Ditulis sendiri supaya tidak bergantung pada data locale `intl` yang harus dimuat dulu.
library;

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// 150000 menjadi `Rp 150.000`.
String formatRupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    // Titik pemisah ribuan dihitung dari kanan.
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}Rp $buffer';
}

/// Tanggal lokal seperti `21 Januari 2027`, sama dengan format web.
String formatTanggal(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_bulan[local.month - 1]} ${local.year}';
}

/// Ukuran file seperti di halaman hasil web: `350 KB` atau `2,4 MB`. Kosong bila tidak diketahui.
String formatFileSize(int? bytes) {
  if (bytes == null || bytes <= 0) return '';
  const mb = 1024 * 1024;
  if (bytes < mb) {
    final kb = (bytes / 1024).round();
    return '${kb < 1 ? 1 : kb} KB';
  }
  return '${(bytes / mb).toStringAsFixed(1).replaceAll('.', ',')} MB';
}
