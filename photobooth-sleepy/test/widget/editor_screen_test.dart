import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/features/auth/data/auth_repository.dart';
import 'package:photobooth_sleepy/features/auth/domain/app_user.dart';
import 'package:photobooth_sleepy/features/editor/data/background_picker.dart';
import 'package:photobooth_sleepy/features/editor/domain/slot_region_detect.dart';
import 'package:photobooth_sleepy/features/editor/presentation/editor_providers.dart';
import 'package:photobooth_sleepy/features/photobooth/data/result_io.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';
import 'package:photobooth_sleepy/shared/widgets/network_thumbnail.dart';

import '../helpers/fake_api.dart';

class _FakeAuth implements AuthRepository {
  _FakeAuth(this.roleName);

  final String roleName;

  @override
  Future<AppUser> me() async => AppUser(id: 'u1', name: 'Uji', email: 'uji@contoh.id', roleName: roleName);

  @override
  Future<LoginResult> login({required String email, required String password}) => throw UnimplementedError();

  @override
  Future<AppUser> register({required String name, required String email, required String password}) =>
      throw UnimplementedError();
}

/// Bingkai 300x600: dasar hijau, dua kotak putih, dan satu lubang transparan.
Uint8List frame({bool allWhite = false}) {
  final image = img.Image(width: 300, height: 600, numChannels: 4);
  img.fill(image, color: allWhite ? img.ColorRgba8(255, 255, 255, 255) : img.ColorRgba8(30, 80, 50, 255));
  if (!allWhite) {
    void box(int x, int y, int w, int h, img.Color color) =>
        img.fillRect(image, x1: x, y1: y, x2: x + w - 1, y2: y + h - 1, color: color, alphaBlend: false);
    box(20, 20, 260, 250, img.ColorRgba8(255, 255, 255, 255));
    box(20, 300, 260, 150, img.ColorRgba8(255, 255, 255, 255));
    box(100, 480, 100, 90, img.ColorRgba8(0, 0, 0, 0));
  }
  return img.encodePng(image);
}

Map<String, Object?> templateJson({
  String id = 't1',
  String name = 'Strip Lama',
  String status = 'draft',
  String access = 'user',
}) =>
    {
      'id': id,
      'name': name,
      'description': 'Bingkai lama',
      'backgroundUrl': 'uploads/templates/$id.png',
      'slot': 1,
      'slotConfigs': [
        {'slotIndex': 1, 'shape': 'rect', 'x': 20, 'y': 20, 'width': 260, 'height': 250},
      ],
      'isOverlay': true,
      'status': status,
      'accessLevel': access,
    };

void main() {
  late FakeApi api;
  late List<RequestOptions> requests;
  late Map<String, (Object?, int)> routes;
  late Uint8List? picked;
  late List<String> loadedBackgrounds;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester, {String role = 'Admin'}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    container = ProviderContainer.test(overrides: [
      secureTokenStorageProvider.overrideWithValue(api.storage),
      apiClientProvider.overrideWithValue(api.client),
      authRepositoryProvider.overrideWithValue(_FakeAuth(role)),
      myMenusProvider.overrideWith((ref) async => const []),
      networkImageFactoryProvider.overrideWithValue((url) => MemoryImage(Uint8List(0))),
      // Deteksi langsung di test, tanpa isolate.
      editorImageToolsProvider.overrideWithValue(EditorImageTools(
        decode: (bytes) async => SlotDetectionImage.decode(bytes),
        detect: (image, x, y) async => image.detect(x, y),
      )),
      backgroundPickerProvider.overrideWithValue(
        () async => picked == null ? null : PickedBackground(bytes: picked!, filename: 'bingkai.png'),
      ),
      templateBackgroundLoaderProvider.overrideWithValue((url) async {
        loadedBackgrounds.add(url);
        return frame();
      }),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const PhotoboothSleepyApp()));
    await tester.pumpAndSettle();
  }

  GoRouter router() => container.read(appRouterProvider);

  // Request yang dihitung test hanya yang terjadi sejak navigasi ini,
  // bukan dari halaman home role saat aplikasi dibuka.
  Future<void> open(WidgetTester tester, String path, {Object? extra}) async {
    requests.clear();
    router().go(path, extra: extra);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Ketuk gambar di koordinat piksel asli (gambar uji 300 piksel lebarnya).
  Future<void> tapImageAt(WidgetTester tester, double x, double y) async {
    final rect = tester.getRect(find.byKey(const Key('editor-background')));
    final scale = rect.width / 300;
    await tester.tapAt(rect.topLeft + Offset(x, y) * scale);
    await tester.pumpAndSettle();
  }

  double canvasScale(WidgetTester tester) => tester.getRect(find.byKey(const Key('editor-background'))).width / 300;

  Future<void> openDetails(WidgetTester tester) async {
    await tester.tap(find.text('Detail'));
    await tester.pumpAndSettle();
  }

  /// Panel bawah pendek; isi form di bawah harus digulir dulu supaya dibangun.
  Future<void> scrollDetailsTo(WidgetTester tester, Finder finder) async {
    final panel = find.descendant(
      of: find.byType(TabBarView),
      matching: find.byWidgetPredicate((widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down),
    );
    await tester.scrollUntilVisible(finder, 80, scrollable: panel.last);
    await tester.pumpAndSettle();
  }

  List<RequestOptions> sent(String method, String path) =>
      requests.where((r) => r.method == method && r.uri.path == path).toList();

  Map<String, String> fieldsOf(RequestOptions request) => Map.fromEntries((request.data as FormData).fields);

  setUp(() {
    api = FakeApi(token: 'jwt');
    requests = [];
    picked = frame();
    loadedBackgrounds = [];
    routes = {
      'POST /templates': ({...templateJson(id: 'baru', name: 'Strip Pesta'), 'status': 'draft'}, 201),
      'PATCH /templates/t1': (templateJson(name: 'Strip Baru', status: 'published'), 200),
      'GET /templates/t1': (templateJson(), 200),
      'GET /templates': (
        [templateJson(), templateJson(id: 't2', name: 'Strip Terbit', status: 'published', access: 'guest')],
        200,
      ),
      'GET /templates/manage': (
        [templateJson(), templateJson(id: 't2', name: 'Strip Terbit', status: 'published', access: 'guest')],
        200,
      ),
      'DELETE /templates/t1': ({'message': 'Template berhasil dihapus'}, 200),
    };
    api.adapter.respond = (options) {
      requests.add(options);
      final route = routes['${options.method} ${options.uri.path}'];
      return route == null ? jsonBody({'message': 'Cannot ${options.method}'}, 404) : jsonBody(route.$1, route.$2);
    };
  });

  testWidgets('ketuk kotak putih dan lubang transparan membuat slot di piksel asli, lalu simpan baru', (tester) async {
    await pumpApp(tester);
    await open(tester, '/editor');

    await tap(tester, find.text('Pilih Gambar Template'));
    expect(find.byKey(const Key('editor-background')), findsOneWidget);
    // Layar memperkecil gambar; koordinat tetap piksel asli.
    expect(canvasScale(tester), lessThan(1));

    await tapImageAt(tester, 150, 100);
    await tapImageAt(tester, 150, 520);
    expect(find.text('Slot (2)'), findsOneWidget);
    expect(find.text('Slot 1 · Kotak'), findsOneWidget);
    expect(find.text('x 20 · y 20 · 260×250'), findsOneWidget);
    expect(find.text('x 100 · y 480 · 100×90'), findsOneWidget);

    // Ketuk area berwarna hanya memberi petunjuk, tidak membuat slot.
    await tapImageAt(tester, 10, 10);
    expect(find.text('Ketuk area putih atau transparan pada gambar untuk membuat slot.'), findsOneWidget);
    expect(find.text('Slot (2)'), findsOneWidget);

    await openDetails(tester);
    await tester.enterText(find.byKey(const Key('template-name')), 'Strip Pesta');
    await tester.enterText(find.byKey(const Key('template-description')), 'Untuk acara kantor');
    // Admin tidak mengatur status dan akses, sama seperti web.
    await scrollDetailsTo(tester, find.text('Status dan akses template diatur oleh Super Admin.'));
    expect(find.byKey(const Key('template-status')), findsNothing);
    await tap(tester, find.byKey(const Key('editor-save')));

    final request = sent('POST', '/templates').single;
    final fields = fieldsOf(request);
    expect(fields['name'], 'Strip Pesta');
    expect(fields['description'], 'Untuk acara kantor');
    expect(fields['slot'], '2');
    expect(fields['isOverlay'], 'false');
    expect(jsonDecode(fields['slotConfigs']!), [
      {'slotIndex': 1, 'shape': 'rect', 'x': 20, 'y': 20, 'width': 260, 'height': 250},
      {'slotIndex': 2, 'shape': 'rect', 'x': 100, 'y': 480, 'width': 100, 'height': 90},
    ]);
    expect(fields.containsKey('status'), isFalse);
    expect(fields.containsKey('accessLevel'), isFalse);
    final file = (request.data as FormData).files.single;
    expect(file.key, 'background');
    expect(file.value.filename, 'bingkai.png');
    expect(find.text('Template "Strip Pesta" tersimpan sebagai draft.'), findsOneWidget);
  });

  testWidgets('area putih yang menyentuh tepi gambar ditolak dengan pesan web', (tester) async {
    picked = frame(allWhite: true);
    await pumpApp(tester);
    await open(tester, '/editor');
    await tap(tester, find.text('Pilih Gambar Template'));

    await tapImageAt(tester, 150, 300);

    expect(
      find.text('Area putih terhubung ke tepi gambar. Ketuk di dalam kotak foto yang dibatasi bingkai, atau tambah slot manual.'),
      findsOneWidget,
    );
    expect(find.text('Slot (0)'), findsOneWidget);
  });

  testWidgets('mode deteksi mati: ketuk gambar tidak membuat slot', (tester) async {
    await pumpApp(tester);
    await open(tester, '/editor');
    await tap(tester, find.text('Pilih Gambar Template'));

    await tap(tester, find.byKey(const Key('detect-mode')));
    await tapImageAt(tester, 150, 100);

    expect(find.text('Slot (0)'), findsOneWidget);
  });

  testWidgets('geser dan tarik handle sudut mengubah koordinat piksel asli', (tester) async {
    await pumpApp(tester);
    await open(tester, '/editor');
    await tap(tester, find.text('Pilih Gambar Template'));
    await tapImageAt(tester, 150, 100);
    expect(find.text('x 20 · y 20 · 260×250'), findsOneWidget);
    final scale = canvasScale(tester);
    // Jarak geser dalam piksel asli, cukup jauh di layar untuk melewati batas mulai drag.
    final shift = (60 / scale).roundToDouble();

    await tester.drag(find.byKey(const Key('slot-body-1')), Offset(0, shift * scale));
    await tester.pumpAndSettle();
    expect(find.text('x 20 · y ${20 + shift.toInt()} · 260×250'), findsOneWidget);

    // Tarik handle kanan bawah ke kiri: lebar berkurang, posisi kiri atas tetap.
    await tester.drag(find.byKey(const Key('slot-handle-1-bottomRight')), Offset(-shift * scale, 0));
    await tester.pumpAndSettle();
    expect(find.text('x 20 · y ${20 + shift.toInt()} · ${260 - shift.toInt()}×250'), findsOneWidget);
  });

  testWidgets('tambah kotak dan bulat manual, duplikat, lalu hapus merapikan nomor', (tester) async {
    await pumpApp(tester);
    await open(tester, '/editor');
    await tap(tester, find.text('Pilih Gambar Template'));

    await tap(tester, find.text('Kotak'));
    // Ukuran bawaan web untuk gambar 300x600.
    expect(find.text('x 16 · y 16 · 135×101'), findsOneWidget);
    await tap(tester, find.text('Bulat'));
    expect(find.text('Slot 2 · Bulat'), findsOneWidget);

    await tap(tester, find.byKey(const Key('slot-duplicate-1')));
    expect(find.text('Slot (3)'), findsOneWidget);
    expect(find.text('x 16 · y 129 · 135×101'), findsOneWidget);

    await tap(tester, find.byKey(const Key('slot-delete-1')));
    expect(find.text('Slot (2)'), findsOneWidget);
    expect(find.text('Slot 1 · Bulat'), findsOneWidget);
    expect(find.text('Slot 2 · Kotak'), findsOneWidget);
  });

  testWidgets('simpan tanpa nama ditolak sebelum mengirim, nama dibatasi 20 karakter', (tester) async {
    await pumpApp(tester);
    await open(tester, '/editor');
    await tap(tester, find.text('Pilih Gambar Template'));
    await tapImageAt(tester, 150, 100);

    await tap(tester, find.byKey(const Key('editor-save')));
    expect(find.text('Nama template wajib diisi sebelum menyimpan.'), findsOneWidget);
    expect(sent('POST', '/templates'), isEmpty);

    await openDetails(tester);
    await tester.enterText(find.byKey(const Key('template-name')), 'Nama Template Yang Terlalu Panjang');
    final field = tester.widget<TextField>(find.byKey(const Key('template-name')));
    expect(field.controller!.text, hasLength(20));
  });

  testWidgets('Super Admin membuka template lama, publish, dan PATCH tanpa upload ulang background', (tester) async {
    await pumpApp(tester, role: 'Super Admin');
    await open(tester, '/editor?template=t1');

    expect(find.text('Edit Template'), findsOneWidget);
    expect(sent('GET', '/templates/t1'), hasLength(1));
    expect(loadedBackgrounds.single, endsWith('/uploads/templates/t1.png'));
    expect(find.text('x 20 · y 20 · 260×250'), findsOneWidget);

    await openDetails(tester);
    expect(find.text('Strip Lama'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('template-name')), 'Strip Baru');
    await scrollDetailsTo(tester, find.byKey(const Key('template-access')));
    await tap(tester, find.byKey(const Key('template-status')));
    await tester.tap(find.text('Published').last);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('editor-save')));

    final request = sent('PATCH', '/templates/t1').single;
    final fields = fieldsOf(request);
    expect(fields['name'], 'Strip Baru');
    expect(fields['status'], 'published');
    expect(fields['accessLevel'], 'user');
    expect(fields['isOverlay'], 'true');
    expect(fields['slot'], '1');
    expect((request.data as FormData).files, isEmpty);
    expect(sent('POST', '/templates'), isEmpty);
    expect(find.text('Template "Strip Baru" berhasil diperbarui.'), findsOneWidget);
  });

  testWidgets('Template Saya: buka editor dari daftar tanpa memuat ulang, hapus hanya untuk draft', (tester) async {
    await pumpApp(tester);
    await open(tester, '/editor/templates');
    expect(sent('GET', '/templates'), hasLength(1));
    expect(find.text('Strip Lama'), findsOneWidget);
    expect(find.text('Strip Terbit'), findsOneWidget);

    // Template published milik Admin tidak bisa dihapus dan tidak ada pilihan status.
    await tap(tester, find.byKey(const Key('template-menu-t2')));
    expect(find.text('Hapus'), findsNothing);
    expect(find.text('Jadikan Draft'), findsNothing);
    // Ketuk di luar menu, di area isi halaman (di bawah header 48 px shell).
    await tester.tapAt(const Offset(5, 400));
    await tester.pumpAndSettle();

    await tap(tester, find.byKey(const Key('template-menu-t1')));
    await tap(tester, find.text('Hapus'));
    await tap(tester, find.widgetWithText(FilledButton, 'Hapus'));
    expect(sent('DELETE', '/templates/t1'), hasLength(1));
    expect(find.text('Template "Strip Lama" berhasil dihapus.'), findsOneWidget);
    expect(sent('GET', '/templates'), hasLength(2));

    await tap(tester, find.text('Strip Terbit'));
    expect(find.text('Edit Template'), findsOneWidget);
    expect(sent('GET', '/templates/t2'), isEmpty);
    expect(loadedBackgrounds.single, endsWith('/uploads/templates/t2.png'));
  });

  testWidgets('Kelola Template: Super Admin mengubah status langsung dari daftar', (tester) async {
    routes['PATCH /templates/t2'] = (templateJson(id: 't2', name: 'Strip Terbit', status: 'disabled'), 200);
    await pumpApp(tester, role: 'Super Admin');
    await open(tester, '/super-admin/templates');
    expect(sent('GET', '/templates/manage'), hasLength(1));

    await tap(tester, find.byKey(const Key('template-menu-t2')));
    expect(find.text('Hapus'), findsOneWidget);
    await tap(tester, find.text('Jadikan Disabled'));

    final fields = fieldsOf(sent('PATCH', '/templates/t2').single);
    expect(fields, {'status': 'disabled'});
    expect(find.text('Status template "Strip Terbit" diubah menjadi disabled.'), findsOneWidget);
    expect(sent('GET', '/templates/manage'), hasLength(2));
  });

  testWidgets('User biasa tidak bisa membuka editor', (tester) async {
    await pumpApp(tester, role: 'User');
    await open(tester, '/editor');

    expect(router().routerDelegate.currentConfiguration.uri.path, '/photobooth');
    expect(find.text('Editor Template'), findsNothing);
  });
}
