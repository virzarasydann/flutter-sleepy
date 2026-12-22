import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Membuka URL di aplikasi luar (browser), misal untuk mengunduh foto hasil.
/// Berupa provider supaya test bisa menggantinya tanpa membuka browser.
final externalUrlOpenerProvider = Provider<Future<bool> Function(Uri uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
