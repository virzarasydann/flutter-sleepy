import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:photobooth_sleepy/app.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/core/router/app_router.dart';
import 'package:photobooth_sleepy/core/storage/secure_token_storage.dart';
import 'package:photobooth_sleepy/features/auth/data/auth_repository.dart';
import 'package:photobooth_sleepy/features/auth/domain/app_user.dart';
import 'package:photobooth_sleepy/features/photobooth/data/photo_camera.dart';
import 'package:photobooth_sleepy/features/templates/presentation/templates_provider.dart';
import 'package:photobooth_sleepy/shared/widgets/app_shell.dart';
import 'package:photobooth_sleepy/shared/widgets/network_thumbnail.dart';

import '../helpers/fake_api.dart';
import '../helpers/fake_camera.dart';

class _FakeAuth implements AuthRepository {
  _FakeAuth(this.roleName);

  final String roleName;

  @override
  Future<AppUser> me() async => AppUser(id: 'u1', name: 'Raja', email: 'raja@contoh.id', roleName: roleName);

  @override
  Future<LoginResult> login({required String email, required String password}) => throw UnimplementedError();

  @override
  Future<AppUser> register({required String name, required String email, required String password}) =>
      throw UnimplementedError();
}

final roles = [
  {'id': 'r1', 'name': 'Super Admin', 'status': 'Aktif'},
  {'id': 'r2', 'name': 'Admin', 'status': 'Aktif'},
  {'id': 'r3', 'name': 'User', 'status': 'Aktif'},
  {'id': 'r4', 'name': 'Fotografer', 'status': 'Tidak Aktif'},
];

final users = [
  {'id': 'u1', 'name': 'Raja', 'email': 'raja@contoh.id', 'idRole': 'r1', 'isActive': true},
  // Server lama bisa saja ikut mengirim hash password; aplikasi tidak boleh menampilkannya.
  {'id': 'u2', 'name': 'Rina', 'email': 'rina@contoh.id', 'idRole': 'r3', 'isActive': true, 'password': r'$2b$10$hashrahasia'},
  {'id': 'u3', 'name': 'Budi', 'email': 'budi@contoh.id', 'idRole': 'r2', 'isActive': false},
];

final menus = [
  {
    'id': 'm1',
    'code': 'booth_kamera',
    'label': 'Photobooth',
    'path': '/member',
    'icon': 'camera',
    'section': 'utama',
    'sortOrder': 10,
    'isActive': true,
    'roleIds': ['r2', 'r3'],
  },
];

final packages = {
  'message': 'Berhasil',
  'data': [
    {
      'id': 'p1',
      'name': 'Paket Hemat',
      'description': 'Cocok untuk acara kecil',
      'status': 'AKTIF',
      'populer': false,
      'harga': 500000,
      'satuan': '/ 2 jam',
      'catatan': '',
    },
    {
      'id': 'p2',
      'name': 'Paket Lama',
      'description': 'Tidak dijual lagi',
      'status': 'NON_AKTIF',
      'populer': false,
      'harga': 300000,
      'satuan': '/ jam',
      'catatan': '',
    },
  ],
};

final logs = [
  {'id': 'l1', 'prompt': 'Ide pose lucu?', 'responses': 'Coba pose saling tunjuk.', 'userId': 'u2', 'createdAt': '2026-12-20T09:00:00.000Z'},
  {'id': 'l2', 'prompt': 'Warna bingkai?', 'responses': 'Hijau tua cocok.', 'userId': 'u9', 'createdAt': '2026-12-21T09:00:00.000Z'},
];

void main() {
  late FakeApi api;
  late List<RequestOptions> requests;
  late Map<String, (Object?, int)> routes;
  late ProviderContainer container;

  Future<void> pumpApp(WidgetTester tester, {String role = 'Super Admin'}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    container = ProviderContainer.test(overrides: [
      secureTokenStorageProvider.overrideWithValue(api.storage),
      apiClientProvider.overrideWithValue(api.client),
      authRepositoryProvider.overrideWithValue(_FakeAuth(role)),
      myMenusProvider.overrideWith((ref) async => const []),
      networkImageFactoryProvider.overrideWithValue((url) => MemoryImage(Uint8List(0))),
      templatesProvider.overrideWith((ref) async => const []),
      photoCameraFactoryProvider.overrideWithValue(FakePhotoCamera.new),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const PhotoboothSleepyApp()));
    await tester.pumpAndSettle();
  }

  GoRouter router() => container.read(appRouterProvider);

  String location() => router().routerDelegate.currentConfiguration.uri.path;

  Future<void> open(WidgetTester tester, String path) async {
    requests.clear();
    router().go(path);
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, Key dropdown, String option) async {
    await tap(tester, find.byKey(dropdown));
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  // Field yang masih fokus menggulir sheet kembali ke dirinya; lepas fokus dulu seperti
  // saat jari mengetuk tombol.
  Future<void> save(WidgetTester tester) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('admin-form-save')));
  }

  List<RequestOptions> sent(String method, String path) =>
      requests.where((r) => r.method == method && r.uri.path == path).toList();

  setUp(() {
    api = FakeApi(token: 'jwt');
    requests = [];
    routes = {
      'GET /roles': (roles, 200),
      'GET /users': (users, 200),
      'GET /menus': (menus, 200),
      'GET /package': (packages, 200),
      'GET /histories-log-ai': (logs, 200),
      'PATCH /users/u2': ({...users[1], 'idRole': 'r2'}, 200),
      'POST /users': ({'id': 'u4', 'name': 'Sari', 'email': 'sari@contoh.id', 'idRole': 'r3', 'isActive': true}, 201),
      'DELETE /users/u2': (users[1], 200),
      'PATCH /roles/r2': ({...roles[1], 'status': 'Tidak Aktif'}, 200),
      'DELETE /roles/r4': ({'statusCode': 500, 'message': 'Internal server error'}, 500),
      'POST /menus': ({...menus.first, 'id': 'm2', 'code': 'galeri_saya', 'roleIds': <String>[]}, 201),
      'PUT /menus/m2/roles': ({...menus.first, 'id': 'm2'}, 200),
      'DELETE /menus/m1': ({'message': 'Menu dihapus'}, 200),
      'POST /package': ({'message': 'Berhasil', 'data': (packages['data'] as List).first}, 201),
    };
    api.adapter.respond = (options) {
      requests.add(options);
      final route = routes['${options.method} ${options.uri.path}'];
      return route == null ? jsonBody({'message': 'Cannot ${options.method}'}, 404) : jsonBody(route.$1, route.$2);
    };
  });

  testWidgets('beranda Super Admin membuka semua layar pengelolaan', (tester) async {
    await pumpApp(tester);

    expect(location(), '/super-admin');
    for (final title in ['Manajemen Akun', 'Manajemen Role', 'Manajemen Menu', 'Manajemen Paket', 'Kelola Template', 'Riwayat Log AI']) {
      expect(find.text(title), findsOneWidget);
    }
    await tap(tester, find.text('Manajemen Akun'));
    expect(location(), '/super-admin/users');
  });

  group('Manajemen Akun', () {
    testWidgets('daftar user tampil dengan nama role, tanpa password', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/users');

      expect(find.text('Rina'), findsOneWidget);
      expect(find.text('rina@contoh.id'), findsOneWidget);
      expect(find.textContaining(r'$2b$'), findsNothing);
      expect(find.textContaining('hashrahasia'), findsNothing);
      // Total 3 akun, 2 aktif.
      expect(find.byKey(const Key('stat-TOTAL PENGGUNA')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('stat-TOTAL PENGGUNA')), matching: find.text('3')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('stat-AKUN AKTIF')), matching: find.text('2')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('user-row-u3')), matching: find.text('Admin · Nonaktif')), findsOneWidget);
      // Super Admin tidak bisa dihapus dari aplikasi.
      expect(find.byKey(const Key('user-delete-u1')), findsNothing);
    });

    testWidgets('mengubah role user mengirim idRole yang benar, password kosong tidak dikirim', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/users');

      await tap(tester, find.byKey(const Key('user-edit-u2')));
      expect(find.text('Edit Akun'), findsOneWidget);
      await pick(tester, const Key('user-role'), 'Admin');
      await save(tester);

      final request = sent('PATCH', '/users/u2').single;
      expect(request.data, {'name': 'Rina', 'email': 'rina@contoh.id', 'idRole': 'r2'});
      expect(find.text('Edit Akun'), findsNothing);
      expect(sent('GET', '/users'), hasLength(2));
    });

    testWidgets('pilihan role hanya Admin dan User', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/users');

      await tap(tester, find.byKey(const Key('admin-add')));
      await tap(tester, find.byKey(const Key('user-role')));

      expect(find.text('Admin'), findsWidgets);
      expect(find.text('Fotografer'), findsNothing);
      expect(find.descendant(of: find.byType(DropdownMenuItem<String>), matching: find.text('Super Admin')), findsNothing);
    });

    testWidgets('tambah akun: password awal minimal 6, lalu POST dengan role bawaan User', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/users');

      await tap(tester, find.byKey(const Key('admin-add')));
      await tester.enterText(find.byKey(const Key('user-name')), 'Sari');
      await tester.enterText(find.byKey(const Key('user-email')), 'sari@contoh.id');
      await tester.enterText(find.byKey(const Key('user-password')), '123');
      await save(tester);
      expect(find.text('Password awal wajib diisi minimal 6 karakter saat menambah akun.'), findsOneWidget);
      expect(sent('POST', '/users'), isEmpty);

      await tester.enterText(find.byKey(const Key('user-password')), 'rahasia1');
      await save(tester);
      expect(sent('POST', '/users').single.data, {
        'name': 'Sari',
        'email': 'sari@contoh.id',
        'password': 'rahasia1',
        'idRole': 'r3',
        'isActive': true,
      });
    });

    testWidgets('menghapus akun meminta konfirmasi dulu', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/users');

      await tap(tester, find.byKey(const Key('user-delete-u2')));
      expect(find.text('Hapus akun?'), findsOneWidget);
      await tap(tester, find.text('Batal'));
      expect(sent('DELETE', '/users/u2'), isEmpty);

      await tap(tester, find.byKey(const Key('user-delete-u2')));
      await tap(tester, find.widgetWithText(FilledButton, 'Hapus'));
      expect(sent('DELETE', '/users/u2'), hasLength(1));
    });

    testWidgets('status akun diubah langsung lewat switch, kecuali akun sendiri', (tester) async {
      routes['PATCH /users/u3'] = ({...users[2], 'isActive': true}, 200);
      await pumpApp(tester);
      await open(tester, '/super-admin/users');

      await tap(tester, find.byKey(const Key('user-active-u3')));
      expect(sent('PATCH', '/users/u3').single.data, {'isActive': true});

      final self = tester.widget<Switch>(find.byKey(const Key('user-active-u1')));
      expect(self.onChanged, isNull);
    });
  });

  group('Manajemen Role', () {
    testWidgets('role sistem: nama dikunci dan tidak bisa dihapus; edit hanya kirim status', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/roles');

      expect(find.byKey(const Key('role-delete-r1')), findsNothing);
      expect(find.byKey(const Key('role-delete-r4')), findsOneWidget);

      await tap(tester, find.byKey(const Key('role-edit-r2')));
      final name = tester.widget<TextField>(find.byKey(const Key('role-name')));
      expect(name.enabled, isFalse);
      await pick(tester, const Key('role-status'), 'Tidak Aktif');
      await save(tester);

      expect(sent('PATCH', '/roles/r2').single.data, {'status': 'Tidak Aktif'});
    });

    testWidgets('gagal hapus karena masih dipakai menampilkan pesan yang jelas', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/roles');

      await tap(tester, find.byKey(const Key('role-delete-r4')));
      await tap(tester, find.widgetWithText(FilledButton, 'Hapus'));

      expect(
        find.text('Role "Fotografer" tidak dapat dihapus. Pastikan tidak ada akun yang masih memakai role ini.'),
        findsOneWidget,
      );
    });

    testWidgets('pencarian dan filter status menyaring daftar', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/roles');

      await tester.enterText(find.byKey(const Key('admin-search')), 'foto');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('role-row-r4')), findsOneWidget);
      expect(find.byKey(const Key('role-row-r2')), findsNothing);

      await tester.enterText(find.byKey(const Key('admin-search')), '');
      await pick(tester, const Key('admin-status-filter'), 'Aktif');
      expect(find.byKey(const Key('role-row-r4')), findsNothing);
      expect(find.byKey(const Key('role-row-r1')), findsOneWidget);
    });
  });

  group('Manajemen Menu', () {
    testWidgets('daftar menampilkan role yang terhubung', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/menus');

      final row = find.byKey(const Key('menu-row-m1'));
      expect(find.descendant(of: row, matching: find.text('Admin, User')), findsOneWidget);
      expect(find.descendant(of: row, matching: find.textContaining('/member')), findsOneWidget);
    });

    testWidgets('tambah menu: kode divalidasi, lalu menu disimpan dan dihubungkan ke role', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/menus');

      await tap(tester, find.byKey(const Key('admin-add')));
      await tester.enterText(find.byKey(const Key('menu-label')), 'Galeri Saya');
      await tester.enterText(find.byKey(const Key('menu-code')), 'Galeri Saya');
      await save(tester);
      expect(find.text('Kode menu hanya boleh berisi huruf kecil, angka, dan garis bawah.'), findsOneWidget);
      expect(sent('POST', '/menus'), isEmpty);

      await tester.enterText(find.byKey(const Key('menu-code')), 'galeri_saya');
      await pick(tester, const Key('menu-path'), '/galeri');
      await pick(tester, const Key('menu-icon'), 'Galeri (galeri)');
      await tap(tester, find.byKey(const Key('menu-role-r2')));
      await tap(tester, find.byKey(const Key('menu-role-r3')));
      await save(tester);

      expect(sent('POST', '/menus').single.data, {
        'code': 'galeri_saya',
        'label': 'Galeri Saya',
        'path': '/galeri',
        'icon': 'galeri',
        'section': 'utama',
        'sortOrder': 20,
        'badgeText': null,
        'badgeVariant': null,
        'isActive': true,
      });
      expect(sent('PUT', '/menus/m2/roles').single.data, {'roleIds': ['r2', 'r3']});
    });

    testWidgets('menghapus menu meminta konfirmasi', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/menus');

      await tap(tester, find.byKey(const Key('menu-delete-m1')));
      expect(find.textContaining('Semua pemetaan role untuk menu ini juga akan ikut terhapus.'), findsOneWidget);
      await tap(tester, find.widgetWithText(FilledButton, 'Hapus Menu'));

      expect(sent('DELETE', '/menus/m1'), hasLength(1));
    });
  });

  group('Manajemen Paket', () {
    testWidgets('paket nonaktif tetap tampil untuk dikelola', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/packages');

      expect(find.text('Paket Hemat'), findsOneWidget);
      expect(find.text('Paket Lama'), findsOneWidget);
    });

    testWidgets('harga negatif ditolak form, harga valid dikirim sebagai angka', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/packages');

      await tap(tester, find.byKey(const Key('admin-add')));
      await tester.enterText(find.byKey(const Key('package-name')), 'Paket Event');
      await tester.enterText(find.byKey(const Key('package-description')), 'Untuk acara besar');
      await tester.enterText(find.byKey(const Key('package-price')), '-5000');
      await save(tester);
      expect(find.text('Harga harus berupa angka bulat 0 atau lebih.'), findsOneWidget);
      expect(sent('POST', '/package'), isEmpty);

      await tester.enterText(find.byKey(const Key('package-price')), '1500000');
      await tester.enterText(find.byKey(const Key('package-unit')), '/ 4 jam');
      await save(tester);

      expect(sent('POST', '/package').single.data, {
        'name': 'Paket Event',
        'description': 'Untuk acara besar',
        'status': 'AKTIF',
        'populer': false,
        'harga': 1500000,
        'satuan': '/ 4 jam',
        'catatan': '',
      });
    });
  });

  group('Riwayat Log AI', () {
    testWidgets('Super Admin melihat daftar terbaru dulu dan detail log', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/history-log');

      final first = tester.getTopLeft(find.byKey(const Key('log-row-l2')));
      final second = tester.getTopLeft(find.byKey(const Key('log-row-l1')));
      expect(first.dy, lessThan(second.dy));
      expect(find.descendant(of: find.byKey(const Key('log-row-l1')), matching: find.text('Rina')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('log-row-l2')), matching: find.text('Pengguna tidak dikenal')), findsOneWidget);

      await tap(tester, find.byKey(const Key('log-row-l1')));
      expect(find.text('Coba pose saling tunjuk.'), findsWidgets);
      expect(find.text('Detail Log AI'), findsOneWidget);
    });

    testWidgets('jawaban server bukan daftar tampil sebagai belum ada data', (tester) async {
      routes['GET /histories-log-ai'] = ('This action returns all historiesLogAi', 200);
      await pumpApp(tester);
      await open(tester, '/super-admin/history-log');

      expect(find.text('Belum ada data.'), findsOneWidget);
      expect(find.text('Gagal memuat data'), findsNothing);
    });

    testWidgets('pencarian log tanpa hasil', (tester) async {
      await pumpApp(tester);
      await open(tester, '/super-admin/history-log');

      await tester.enterText(find.byKey(const Key('admin-search')), 'xyz');
      await tester.pumpAndSettle();
      expect(find.text('Log tidak ditemukan.'), findsOneWidget);
    });

    testWidgets('server error tetap tampil dengan tombol coba lagi', (tester) async {
      routes['GET /histories-log-ai'] = ({'message': 'Internal server error'}, 500);
      await pumpApp(tester);
      await open(tester, '/super-admin/history-log');

      expect(find.text('Gagal memuat data'), findsOneWidget);
      expect(find.text('Coba Lagi'), findsOneWidget);
    });

    testWidgets('log AI hanya untuk Super Admin: Admin diarahkan keluar tanpa memuat log', (tester) async {
      await pumpApp(tester, role: 'Admin');
      await open(tester, '/super-admin/history-log');

      expect(location(), '/photobooth');
      expect(sent('GET', '/histories-log-ai'), isEmpty);
    });
  });
}
