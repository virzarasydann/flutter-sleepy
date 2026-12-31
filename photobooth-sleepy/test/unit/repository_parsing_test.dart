import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/core/auth/role.dart';
import 'package:photobooth_sleepy/core/network/api_exception.dart';
import 'package:photobooth_sleepy/features/auth/repositories/auth_repository.dart';
import 'package:photobooth_sleepy/features/gallery/repositories/galleries_repository.dart';
import 'package:photobooth_sleepy/features/public/repositories/demo_packages.dart';
import 'package:photobooth_sleepy/features/public/repositories/package_repository.dart';
import 'package:photobooth_sleepy/features/public/models/package_item.dart';
import 'package:photobooth_sleepy/features/super_admin/repositories/admin_repository.dart';
import 'package:photobooth_sleepy/features/templates/repositories/templates_repository.dart';
import 'package:photobooth_sleepy/features/templates/models/slot_config.dart';
import 'package:photobooth_sleepy/features/templates/models/template.dart';
import 'package:photobooth_sleepy/shared/models/menu_item.dart';

import '../helpers/fake_api.dart';

const templateJson = {
  'id': '7d0c2f4e-1b2a-4c3d-9e8f-0a1b2c3d4e5f',
  'name': 'Bingkai Kopi',
  'description': 'Dua foto, satu bulat',
  'backgroundUrl': 'uploads/templates/template-1734-abc.png',
  'slot': 2,
  'slotConfigs': [
    {'slotIndex': 2, 'shape': 'circle', 'x': 700, 'y': 340, 'width': 300, 'height': 300},
    {'slotIndex': 1, 'shape': 'rect', 'x': 120, 'y': 340, 'width': 600, 'height': 450},
  ],
  'status': 'published',
  'accessLevel': 'guest',
  'ownerId': 'a1b2c3d4-0000-4000-8000-000000000001',
  'isOverlay': true,
  'createdAt': '2026-12-20T10:00:00.000Z',
  'updatedAt': '2026-12-21T08:30:00.000Z',
};

final pngBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

void main() {
  group('templates', () {
    test('daftar template diparsing dengan nama field backend apa adanya', () async {
      final api = FakeApi()..reply([templateJson]);

      final templates = await TemplatesRepository(api.client).list();

      expect(api.request.path, '/templates');
      final template = templates.single;
      expect(template.id, templateJson['id']);
      expect(template.name, 'Bingkai Kopi');
      expect(template.backgroundUrl, 'uploads/templates/template-1734-abc.png');
      expect(template.backgroundImageUrl.endsWith('/uploads/templates/template-1734-abc.png'), isTrue);
      expect(template.backgroundImageUrl.startsWith('https://'), isTrue);
      expect(template.isOverlay, isTrue);
      expect(template.status, TemplateStatus.published);
      expect(template.accessLevel, TemplateAccess.guest);
      expect(template.ownerId, 'a1b2c3d4-0000-4000-8000-000000000001');
      expect(template.createdAt, DateTime.utc(2026, 12, 20, 10));
    });

    test('slotConfigs diurutkan menurut slotIndex dan koordinat tetap piksel asli', () async {
      final api = FakeApi()..reply([templateJson]);

      final slots = (await TemplatesRepository(api.client).list()).single.slotConfigs;

      expect(slots.map((slot) => slot.slotIndex), [1, 2]);
      expect(slots.first, const SlotConfig(
        slotIndex: 1,
        shape: SlotShape.rect,
        x: 120,
        y: 340,
        width: 600,
        height: 450,
      ));
      expect(slots.last.shape, SlotShape.circle);
    });

    test('daftar kosong menghasilkan list kosong, bukan error', () async {
      final api = FakeApi()..reply([]);

      expect(await TemplatesRepository(api.client).list(), isEmpty);
    });

    test('template tanpa slotConfigs tidak crash dan ditandai tidak punya slot', () async {
      final api = FakeApi()
        ..reply([
          {...templateJson, 'slotConfigs': null, 'slot': 0},
          {...templateJson, 'slotConfigs': []},
        ]);

      final templates = await TemplatesRepository(api.client).list();

      expect(templates.map((t) => t.hasSlots), [false, false]);
      expect(templates.first.slotConfigs, isEmpty);
    });

    test('slotConfigs berupa JSON string tetap terbaca', () async {
      final api = FakeApi()
        ..reply({...templateJson, 'slotConfigs': jsonEncode(templateJson['slotConfigs'])});

      final template = await TemplatesRepository(api.client).detail('abc');

      expect(api.request.path, '/templates/abc');
      expect(template.slotConfigs.length, 2);
    });

    test('mine dan manage memanggil endpoint masing-masing', () async {
      final api = FakeApi(token: 'admin')..reply([]);
      final repository = TemplatesRepository(api.client);

      await repository.mine();
      expect(api.request.path, '/templates/mine');

      await repository.manage();
      expect(api.request.path, '/templates/manage');
    });

    test('create mengirim multipart: file background dan slotConfigs sebagai JSON string', () async {
      final api = FakeApi(token: 'admin')..reply(templateJson, 201);
      const slots = [
        SlotConfig(slotIndex: 1, shape: SlotShape.rect, x: 120, y: 340, width: 600, height: 450),
        SlotConfig(slotIndex: 2, shape: SlotShape.circle, x: 700.5, y: 340, width: 300, height: 300),
      ];

      await TemplatesRepository(api.client).create(TemplateInput(
        name: 'Bingkai Kopi',
        description: 'Dua foto',
        slotConfigs: slots,
        isOverlay: true,
        status: TemplateStatus.draft,
        accessLevel: TemplateAccess.user,
        backgroundBytes: pngBytes,
        backgroundFilename: 'bingkai.png',
      ));

      expect(api.request.method, 'POST');
      expect(api.request.path, '/templates');
      expect(api.fileFields, ['background']);
      expect(api.form.files.single.value.contentType.toString(), 'image/png');
      expect(api.field('name'), 'Bingkai Kopi');
      expect(api.field('slot'), '2');
      expect(api.field('isOverlay'), 'true');
      expect(api.field('status'), 'draft');
      expect(api.field('accessLevel'), 'user');
      final sent = jsonDecode(api.field('slotConfigs')!) as List<dynamic>;
      expect(sent.first, {'slotIndex': 1, 'shape': 'rect', 'x': 120, 'y': 340, 'width': 600, 'height': 450});
      expect(sent.last['x'], 700.5);
    });

    test('update memakai PATCH dan tidak mengirim background bila tidak diganti', () async {
      final api = FakeApi(token: 'admin')..reply(templateJson);

      await TemplatesRepository(api.client).update(
        'abc',
        const TemplateInput(name: 'Baru', slotConfigs: [], isOverlay: false),
      );

      expect(api.request.method, 'PATCH');
      expect(api.request.path, '/templates/abc');
      expect(api.fileFields, isEmpty);
      expect(api.field('slot'), '0');
      expect(api.field('isOverlay'), 'false');
      expect(api.field('status'), isNull);
    });
  });

  group('package', () {
    test('GET /package terbungkus { message, data } dengan data kosong menjadi list kosong', () async {
      final api = FakeApi()..reply({'message': 'Tidak ada data package', 'data': []});

      expect(await PackageRepository(api.client).list(), isEmpty);
      expect(api.request.path, '/package');
    });

    test('paket terisi diparsing dengan harga bilangan bulat rupiah', () async {
      final api = FakeApi()
        ..reply({
          'message': 'Berhasil',
          'data': [
            {
              'id': 'p1',
              'name': 'Paket Hemat',
              'description': 'Sewa 3 jam',
              'status': 'AKTIF',
              'populer': true,
              'harga': 750000,
              'satuan': '/ acara',
              'catatan': 'Belum termasuk transport',
            },
          ],
        });

      final item = (await PackageRepository(api.client).list()).single;

      expect(item.name, 'Paket Hemat');
      expect(item.harga, 750000);
      expect(item.status, PackageStatus.aktif);
      expect(item.populer, isTrue);
      expect(item.satuan, '/ acara');
    });

    test('bentuk response paket yang tidak dikenali menjadi error yang jelas', () async {
      final api = FakeApi()..reply([]);

      await expectLater(
        PackageRepository(api.client).list(),
        throwsA(isA<ApiException>()),
      );
    });

    test('paket contoh memenuhi batas API backend', () {
      expect(demoPackages.map((item) => item.id).toSet(), hasLength(demoPackages.length));
      expect(demoPackages.where((item) => item.populer), hasLength(1));
      for (final item in demoPackages) {
        expect(item.name.length, inInclusiveRange(1, 100));
        expect(item.satuan.length, lessThanOrEqualTo(10));
        expect(item.harga, greaterThanOrEqualTo(0));
      }
    });

    test('label satuan tidak menggandakan garis miring', () {
      String label(String satuan) => PackageItem.fromJson({'satuan': satuan}).satuanLabel;

      expect(label('/ bulan'), '/ bulan');
      expect(label('bulan'), '/ bulan');
      expect(label(''), '');
    });

    test('create paket mengirim JSON sesuai DTO', () async {
      final api = FakeApi(token: 'sa')..reply({'id': 'p1', 'name': 'A', 'harga': 1000});

      await PackageRepository(api.client).create(const PackageItem(
        name: 'A',
        description: 'B',
        status: PackageStatus.nonAktif,
        populer: false,
        harga: 1000,
        satuan: '/ jam',
        catatan: '',
      ));

      expect(api.request.method, 'POST');
      expect(api.request.data, {
        'name': 'A',
        'description': 'B',
        'status': 'NON_AKTIF',
        'populer': false,
        'harga': 1000,
        'satuan': '/ jam',
        'catatan': '',
      });
    });
  });

  group('auth', () {
    test('login tidak mengirim token lama dan membaca access_token serta role', () async {
      final api = FakeApi(token: 'lama')
        ..reply({
          'access_token': 'jwt-baru',
          'user': {'id': 'u1', 'name': 'Rina', 'email': 'rina@contoh.id', 'role': 'Admin'},
        }, 201);

      final result = await AuthRepository(api.client).login(email: 'rina@contoh.id', password: 'rahasia');

      expect(api.request.headers.containsKey('Authorization'), isFalse);
      expect(api.request.data, {'email': 'rina@contoh.id', 'password': 'rahasia'});
      expect(result.accessToken, 'jwt-baru');
      expect(result.user.role, Role.admin);
      expect(result.user.name, 'Rina');
    });

    test('register membaca user dari { message, user }', () async {
      final api = FakeApi()
        ..reply({
          'message': 'Registrasi berhasil',
          'user': {'id': 'u2', 'name': 'Budi', 'email': 'budi@contoh.id', 'role': 'User'},
        }, 201);

      final user = await AuthRepository(api.client).register(
        name: 'Budi',
        email: 'budi@contoh.id',
        password: 'rahasia',
      );

      expect(api.request.headers.containsKey('Authorization'), isFalse);
      expect(user.role, Role.user);
    });

    test('me membaca user saat ini', () async {
      final api = FakeApi(token: 'jwt')
        ..reply({'id': 'u3', 'name': 'Sari', 'email': 'sari@contoh.id', 'role': 'Super Admin'});

      final user = await AuthRepository(api.client).me();

      expect(api.request.path, '/auth/me');
      expect(user.role, Role.superAdmin);
    });
  });

  group('galleries', () {
    test('upload share memakai field file dan idTemplates, membaca token dan uploadSecret', () async {
      final api = FakeApi()
        ..reply({
          'token': 'tok123',
          'expiresAt': '2027-01-21T10:00:00.000Z',
          'width': 1200,
          'height': 1800,
          'originalReady': false,
          'uploadSecret': 'rahasia-upload',
        }, 201);

      final result = await GalleriesRepository(api.client).uploadShare(
        pngBytes,
        filename: 'photobooth-strip.jpg',
        templateId: '7d0c2f4e-1b2a-4c3d-9e8f-0a1b2c3d4e5f',
      );

      expect(api.request.path, '/galleries/share');
      expect(api.fileFields, ['file']);
      expect(api.form.files.single.value.contentType.toString(), 'image/jpeg');
      expect(api.field('idTemplates'), '7d0c2f4e-1b2a-4c3d-9e8f-0a1b2c3d4e5f');
      expect(api.field('idUsers'), isNull);
      expect(result.token, 'tok123');
      expect(result.originalReady, isFalse);
      expect(result.uploadSecret, 'rahasia-upload');
      expect(result.expiresAt, DateTime.utc(2027, 1, 21, 10));
    });

    test('upload file asli share memakai header secret tanpa token login', () async {
      final api = FakeApi(token: 'jwt')..reply({'message': 'ok'}, 201);

      await GalleriesRepository(api.client).uploadShareOriginal(
        token: 'tok 1',
        uploadSecret: 'rahasia-upload',
        pngBytes: pngBytes,
      );

      expect(api.request.path, '/galleries/share/tok%201/original');
      expect(api.request.headers['x-share-upload-secret'], 'rahasia-upload');
      expect(api.request.headers.containsKey('Authorization'), isFalse);
      expect(api.fileFields, ['file']);
    });

    test('metadata share diparsing termasuk status file asli', () async {
      final api = FakeApi()
        ..reply({
          'expiresAt': '2027-01-21T10:00:00.000Z',
          'templateName': 'Bingkai Kopi',
          'width': 1200,
          'height': 1800,
          'hasOriginal': false,
          'hasCompressed': true,
          'originalPending': true,
          'compressedBytes': 245000,
        });

      final shared = await GalleriesRepository(api.client).shareMetadata('tok123');

      expect(api.request.path, '/galleries/share/tok123');
      expect(shared.templateName, 'Bingkai Kopi');
      expect(shared.hasOriginal, isFalse);
      expect(shared.hasCompressed, isTrue);
      expect(shared.originalPending, isTrue);
      expect(shared.compressedBytes, 245000);
    });

    test('URL file share mengikuti query web', () {
      final repository = GalleriesRepository(FakeApi().client);

      expect(
        repository.shareFileUrl('tok123', baseUrl: 'https://api.test'),
        'https://api.test/galleries/share/tok123/file',
      );
      expect(
        repository.shareFileUrl(
          'tok123',
          variant: ShareVariant.compressed,
          download: true,
          baseUrl: 'https://api.test',
        ),
        'https://api.test/galleries/share/tok123/file?variant=compressed&download=1',
      );
    });

    test('upload galeri akun memakai field file tanpa idUsers', () async {
      final api = FakeApi(token: 'jwt')
        ..reply({
          'id': 'g1',
          'idUsers': 'u1',
          'idTemplates': 't1',
          'path': 'uploads/galleries/foto-1.png',
          'width': 1200,
          'height': 1800,
          'createdAt': '2026-12-22T09:00:00.000Z',
        }, 201);

      final photo = await GalleriesRepository(api.client).upload(pngBytes, filename: 'foto.png', templateId: 't1');

      expect(api.request.path, '/galleries/upload');
      expect(api.fileFields, ['file']);
      expect(api.field('idUsers'), isNull);
      expect(photo.imageUrl.endsWith('/uploads/galleries/foto-1.png'), isTrue);
      expect(photo.templateId, 't1');
    });

    test('daftar galeri kosong menjadi list kosong', () async {
      final api = FakeApi(token: 'jwt')..reply([]);

      expect(await GalleriesRepository(api.client).list(), isEmpty);
      expect(api.request.path, '/galleries');
    });
  });

  group('menus, users, roles, log AI', () {
    test('menu saya diparsing lengkap dengan activePaths dan section', () async {
      final api = FakeApi(token: 'jwt')
        ..reply([
          {
            'id': 'm1',
            'code': 'galeri',
            'label': 'Galeri',
            'path': '/member/galeri',
            'icon': 'image',
            'section': 'utama',
            'sortOrder': 20,
            'badgeText': 'Baru',
            'badgeVariant': 'success',
            'activePaths': ['/member/galeri'],
            'isActive': true,
          },
        ]);

      final menu = (await AdminRepository(api.client).myMenus()).single;

      expect(api.request.path, '/menus/me');
      expect(menu.path, '/member/galeri');
      expect(menu.section, MenuSection.utama);
      expect(menu.sortOrder, 20);
      expect(menu.activePaths, ['/member/galeri']);
      expect(menu.roleIds, isEmpty);
    });

    test('mengatur role menu memakai PUT dengan roleIds', () async {
      final api = FakeApi(token: 'sa')..reply({'id': 'm1', 'roleIds': ['r1', 'r2']});

      await AdminRepository(api.client).setMenuRoles('m1', ['r1', 'r2']);

      expect(api.request.method, 'PUT');
      expect(api.request.path, '/menus/m1/roles');
      expect(api.request.data, {'roleIds': ['r1', 'r2']});
    });

    test('daftar user membaca idRole dan isActive, tanpa password', () async {
      final api = FakeApi(token: 'sa')
        ..reply([
          {'id': 'u1', 'name': 'Rina', 'email': 'rina@contoh.id', 'idRole': 'r2', 'isActive': false},
        ]);

      final user = (await AdminRepository(api.client).users()).single;

      expect(user.idRole, 'r2');
      expect(user.isActive, isFalse);
      expect(user.role, isNull);
    });

    test('mengubah user hanya mengirim field yang diisi', () async {
      final api = FakeApi(token: 'sa')..reply({'id': 'u1'});

      await AdminRepository(api.client).updateUser('u1', idRole: 'r-admin', isActive: true);

      expect(api.request.method, 'PATCH');
      expect(api.request.data, {'idRole': 'r-admin', 'isActive': true});
    });

    test('daftar role membaca status Aktif', () async {
      final api = FakeApi(token: 'sa')
        ..reply([
          {'id': 'r1', 'name': 'Admin', 'status': 'Aktif'},
          {'id': 'r2', 'name': 'Tamu', 'status': 'Tidak Aktif'},
        ]);

      final roles = await AdminRepository(api.client).roles();

      expect(roles.map((role) => role.isActive), [true, false]);
    });

    test('daftar log AI diparsing', () async {
      final api = FakeApi(token: 'sa')
        ..reply([
          {'id': 'l1', 'prompt': 'Halo', 'responses': 'Hai!', 'createdAt': '2026-12-22T09:00:00.000Z'},
        ]);

      final log = (await AdminRepository(api.client).aiLogs()).single;

      expect(api.request.path, '/histories-log-ai');
      expect(log.prompt, 'Halo');
      expect(log.responses, 'Hai!');
    });

    test('log AI kosong bila jawaban server bukan daftar', () async {
      final api = FakeApi(token: 'sa');
      final repository = AdminRepository(api.client);

      for (final body in ['This action returns all historiesLogAi', null, {'message': 'ok', 'data': []}]) {
        api.reply(body);
        expect(await repository.aiLogs(), isEmpty);
      }
    });
  });
}
