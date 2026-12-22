import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/app.dart';

void main() {
  testWidgets('aplikasi membuka layar awal', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PhotoboothSleepyApp()));
    expect(find.text('photobooth-sleepy'), findsOneWidget);
  });
}
