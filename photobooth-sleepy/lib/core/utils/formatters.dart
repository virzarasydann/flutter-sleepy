library;

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String formatRupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}Rp $buffer';
}

String formatTanggal(DateTime value) {
  final local = value.toLocal();
  return '${local.day} ${_bulan[local.month - 1]} ${local.year}';
}

String formatFileSize(int? bytes) {
  if (bytes == null || bytes <= 0) return '';
  const mb = 1024 * 1024;
  if (bytes < mb) {
    final kb = (bytes / 1024).round();
    return '${kb < 1 ? 1 : kb} KB';
  }
  return '${(bytes / mb).toStringAsFixed(1).replaceAll('.', ',')} MB';
}
