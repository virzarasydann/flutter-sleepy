import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Suara photobooth nyala/mati (store `photoboothAudio` web, bawaan nyala).
/// Untuk sekarang hanya tampilan: aplikasi belum memutar suara (keputusan 19).
class SoundSetting extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final soundEnabledProvider = NotifierProvider<SoundSetting, bool>(SoundSetting.new);
