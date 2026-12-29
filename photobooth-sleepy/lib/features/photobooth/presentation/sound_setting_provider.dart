import 'package:flutter_riverpod/flutter_riverpod.dart';

class SoundSetting extends Notifier<bool> {
  @override
  bool build() => true;

  void toggle() => state = !state;
}

final soundEnabledProvider = NotifierProvider<SoundSetting, bool>(SoundSetting.new);
