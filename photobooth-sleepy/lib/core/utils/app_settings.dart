import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

const _channel = MethodChannel('id.my.prithalize.photobooth_sleepy/app_settings');

final appSettingsOpenerProvider = Provider<Future<void> Function()>((ref) => () async {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await launchUrl(Uri.parse('app-settings:'));
      } else {
        await _channel.invokeMethod<void>('open');
      }
    });
