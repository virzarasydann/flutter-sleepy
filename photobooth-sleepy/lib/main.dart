import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicenses();
  runApp(const ProviderScope(child: PhotoboothSleepyApp()));
}

// Font Pacifico berlisensi SIL OFL 1.1, lisensinya wajib ikut didistribusikan.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL-Pacifico.txt');
    yield LicenseEntryWithLineBreaks(const ['Pacifico'], text);
  });
}
