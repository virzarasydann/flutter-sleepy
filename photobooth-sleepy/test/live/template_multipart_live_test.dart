// Uji kontrak ke API LIVE (Task 2 Step 3). Menulis data sungguhan lalu menghapusnya.
// Keputusan PM 22 Des 2026: pakai akun Super Admin dan baca ulang lewat "get all"
// (GET /templates/manage), karena backend belum mengisi ownerId sehingga /templates/mine kosong.
// Hanya berjalan bila akun diberikan lewat --dart-define, selain itu dilewati:
//
//   flutter test test/live/template_multipart_live_test.dart \
//     --dart-define=LIVE_ADMIN_EMAIL=... --dart-define=LIVE_ADMIN_PASSWORD=...
//
// ignore_for_file: avoid_print
@Timeout(Duration(minutes: 2))
library;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:photobooth_sleepy/core/auth/role.dart';
import 'package:photobooth_sleepy/core/network/api_client.dart';
import 'package:photobooth_sleepy/features/auth/repositories/auth_repository.dart';
import 'package:photobooth_sleepy/features/templates/repositories/templates_repository.dart';
import 'package:photobooth_sleepy/features/templates/models/slot_config.dart';
import 'package:photobooth_sleepy/features/templates/models/template.dart';

import '../helpers/fake_api.dart';

const _email = String.fromEnvironment('LIVE_ADMIN_EMAIL');
const _password = String.fromEnvironment('LIVE_ADMIN_PASSWORD');

void main() {
  test(
    'kontrak multipart template: buat draft, baca lewat /templates/manage, lalu hapus',
    () async {
      // Token hanya disimpan di memori selama test.
      final storage = FakeTokenStorage();
      final api = ApiClient(tokenStorage: storage);
      addTearDown(api.dispose);
      final templates = TemplatesRepository(api);

      final login = await AuthRepository(api).login(email: _email, password: _password);
      expect(login.user.role, Role.superAdmin, reason: '/templates/manage khusus Super Admin');
      await storage.write(login.accessToken);

      // Background putih kecil buatan sendiri, bukan file milik siapa pun.
      final background = img.encodePng(
        img.fill(img.Image(width: 300, height: 450), color: img.ColorRgb8(255, 255, 255)),
      );
      const slots = [
        SlotConfig(slotIndex: 1, shape: SlotShape.rect, x: 20, y: 30, width: 260, height: 180),
        SlotConfig(slotIndex: 2, shape: SlotShape.circle, x: 75, y: 240, width: 150, height: 150),
      ];
      final name = 'uji-mobile-${DateTime.now().millisecondsSinceEpoch % 1000000}';

      final created = await templates.create(TemplateInput(
        name: name,
        description: 'Uji kontrak multipart aplikasi mobile, aman dihapus.',
        slotConfigs: slots,
        isOverlay: true,
        status: TemplateStatus.draft,
        accessLevel: TemplateAccess.user,
        backgroundBytes: background,
        backgroundFilename: 'uji-mobile.png',
      ));
      print('[live] template uji dibuat: id=${created.id} name=$name at=${DateTime.now().toIso8601String()}');

      // Data uji tetap dihapus walaupun ada assertion yang gagal.
      var deleted = false;
      addTearDown(() async {
        if (deleted) return;
        try {
          await templates.delete(created.id);
          print('[live] template uji dihapus lewat tearDown');
        } catch (error) {
          print('[live] GAGAL menghapus template uji id=${created.id}: $error');
        }
      });

      print('[live] hasil create: ownerId=${created.ownerId} status=${created.status.name} '
          'access=${created.accessLevel.name} slot=${created.slot} slotConfigs=${created.slotConfigs}');

      // Hanya informasi: ownerId kosong membuat /templates/mine tidak memuat template ini.
      final mine = await templates.mine();
      print('[live] /templates/mine memuat template uji? ${mine.any((t) => t.id == created.id)}');

      final all = await templates.manage();
      final matches = all.where((template) => template.id == created.id).toList();
      expect(matches, hasLength(1), reason: 'template uji harus terbaca lewat GET /templates/manage');
      final readBack = matches.single;
      expect(readBack.slotConfigs, slots, reason: 'slotConfigs harus kembali sama persis');
      expect(readBack.slot, slots.length);
      expect(readBack.name, name);
      expect(readBack.status, TemplateStatus.draft);
      expect(readBack.accessLevel, TemplateAccess.user);
      expect(readBack.isOverlay, isTrue);
      expect(readBack.backgroundUrl, startsWith('uploads/templates/'));
      print('[live] backgroundUrl=${readBack.backgroundUrl}');

      // Background bisa diunduh lewat URL hasil resolveAssetUrl.
      final image = await Dio().get<List<int>>(
        readBack.backgroundImageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      expect(image.statusCode, 200);

      await templates.delete(created.id);
      deleted = true;
      final remaining = await templates.manage();
      expect(remaining.where((template) => template.id == created.id), isEmpty);
      print('[live] template uji terhapus bersih');
    },
    skip: _email.isEmpty || _password.isEmpty
        ? 'Uji live dilewati: berikan LIVE_ADMIN_EMAIL dan LIVE_ADMIN_PASSWORD lewat --dart-define'
        : false,
  );
}
