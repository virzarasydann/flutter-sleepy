import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/utils/formatters.dart';

void main() {
  test('rupiah memakai titik pemisah ribuan', () {
    expect(formatRupiah(0), 'Rp 0');
    expect(formatRupiah(500), 'Rp 500');
    expect(formatRupiah(150000), 'Rp 150.000');
    expect(formatRupiah(1250000), 'Rp 1.250.000');
  });

  test('tanggal memakai nama bulan Indonesia', () {
    expect(formatTanggal(DateTime(2027, 1, 21)), '21 Januari 2027');
    expect(formatTanggal(DateTime(2026, 12, 5)), '5 Desember 2026');
  });

  test('ukuran file seperti halaman hasil web', () {
    expect(formatFileSize(null), '');
    expect(formatFileSize(0), '');
    expect(formatFileSize(200), '1 KB');
    expect(formatFileSize(358400), '350 KB');
    expect(formatFileSize(2516582), '2,4 MB');
  });
}
