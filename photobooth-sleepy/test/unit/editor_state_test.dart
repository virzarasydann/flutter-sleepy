import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:photobooth_sleepy/features/editor/models/editor_state.dart';
import 'package:photobooth_sleepy/features/editor/models/slot_region_detect.dart';
import 'package:photobooth_sleepy/features/templates/repositories/templates_repository.dart';
import 'package:photobooth_sleepy/features/templates/models/slot_config.dart';
import 'package:photobooth_sleepy/features/templates/models/template.dart';

import '../helpers/fake_api.dart';

SlotRect white(int x, int y, int w, int h) =>
    SlotRect(x: x, y: y, width: w, height: h, mode: SlotDetectMode.white);

SlotConfig rect(int index, num x, num y, num w, num h) => SlotConfig(
      slotIndex: index,
      shape: SlotShape.rect,
      x: x.toDouble(),
      y: y.toDouble(),
      width: w.toDouble(),
      height: h.toDouble(),
    );

void main() {
  group('slot hasil deteksi', () {
    test('masuk daftar dengan slotIndex berurutan dan langsung terpilih', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800);
      state = state.addDetected(white(40, 50, 520, 400));
      state = state.addDetected(white(40, 500, 520, 400));

      expect(state.slotConfigs, [rect(1, 40, 50, 520, 400), rect(2, 40, 500, 520, 400)]);
      expect(state.selectedId, state.slots.last.id);
    });

    test('kotak yang hampir sama dengan slot yang ada hanya memilih slot itu', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800)
          .addDetected(white(40, 50, 520, 400))
          .addDetected(white(40, 500, 520, 400));
      final first = state.slots.first.id;

      state = state.addDetected(white(52, 60, 535, 385));

      expect(state.slots, hasLength(2));
      expect(state.selectedId, first);
    });
  });

  group('tambah slot manual, sama seperti web', () {
    test('slot kotak memakai ukuran bawaan dan bergeser tiap slot baru', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800).addRect();
      expect(state.slotConfigs.single, rect(1, 18, 18, 270, 203));

      state = state.addRect();
      expect(state.slotConfigs.last, rect(2, 36, 36, 270, 203));
    });

    test('slot bulat selalu lingkaran dengan lebar sama dengan tinggi', () {
      final state = EditorState.empty(imageWidth: 600, imageHeight: 1800).addCircle();

      expect(
        state.slotConfigs.single,
        const SlotConfig(slotIndex: 1, shape: SlotShape.circle, x: 18, y: 18, width: 168, height: 168),
      );
    });
  });

  group('duplikat', () {
    test('ukuran sama, tepat di bawah slot asal bila muat', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800).addDetected(white(40, 50, 520, 400));
      state = state.duplicate(state.slots.single.id);

      // Jarak = max(12, 8 persen tinggi) = 32.
      expect(state.slotConfigs.last, rect(2, 40, 482, 520, 400));
      expect(state.selectedId, state.slots.last.id);
    });

    test('ke kanan bila di bawah tidak muat', () {
      var state = EditorState.empty(imageWidth: 1000, imageHeight: 500).addDetected(white(20, 200, 300, 250));
      state = state.duplicate(state.slots.single.id);

      expect(state.slotConfigs.last, rect(2, 340, 200, 300, 250));
    });

    test('bergeser serong di dalam gambar bila bawah dan kanan tidak muat', () {
      var state = EditorState.empty(imageWidth: 400, imageHeight: 400).addDetected(white(100, 100, 250, 250));
      state = state.duplicate(state.slots.single.id);

      expect(state.slotConfigs.last, rect(2, 138, 138, 250, 250));
    });

    test('slot bulat tetap bulat', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800).addCircle();
      state = state.duplicate(state.slots.single.id);

      expect(state.slotConfigs.last.shape, SlotShape.circle);
      expect(state.slotConfigs.last.y, 18 + 168 + 13);
    });
  });

  test('hapus slot merapikan slotIndex', () {
    var state = EditorState.empty(imageWidth: 600, imageHeight: 1800)
        .addDetected(white(40, 50, 520, 400))
        .addDetected(white(40, 500, 520, 400))
        .addDetected(white(40, 950, 520, 400));
    final middle = state.slots[1].id;

    state = state.remove(middle);

    expect(state.slotConfigs, [rect(1, 40, 50, 520, 400), rect(2, 40, 950, 520, 400)]);
    expect(state.selectedId, isNull);
  });

  group('koordinat piksel asli', () {
    test('viewport memperkecil gambar tanpa mengubah koordinat slot', () {
      final viewport = EditorViewport.fit(imageWidth: 1200, imageHeight: 3600, maxWidth: 300, maxHeight: 2000);
      expect(viewport.scale, 0.25);
      expect(viewport.displaySize, const Size(300, 900));

      // Tap layar (10, 20) = piksel asli (40, 80).
      expect(viewport.toImage(const Offset(10, 20)), const Offset(40, 80));

      var state = EditorState.empty(imageWidth: 1200, imageHeight: 3600).addDetected(white(100, 200, 400, 300));
      final id = state.slots.single.id;
      // Geser 10 x 5 piksel layar = 40 x 20 piksel asli.
      state = state.move(id, viewport.toImageDelta(const Offset(10, 5))).settle(id);

      expect(state.slotConfigs.single, rect(1, 140, 220, 400, 300));
      expect(viewport.toScreen(state.slots.single), const Rect.fromLTWH(35, 55, 100, 75));
    });

    test('geser dan ubah ukuran dengan pecahan piksel dibulatkan saat gesture selesai', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 900).addDetected(white(100, 100, 200, 200));
      final id = state.slots.single.id;

      state = state.move(id, const Offset(0.4, 0.4)).move(id, const Offset(0.4, 0.4));
      expect(state.slots.single.x, closeTo(100.8, 1e-9));

      state = state.settle(id);
      expect(state.slotConfigs.single, rect(1, 101, 101, 200, 200));
    });

    test('slot tidak bisa digeser keluar gambar', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 900).addDetected(white(100, 100, 200, 200));
      final id = state.slots.single.id;

      state = state.move(id, const Offset(-500, 2000));

      expect(state.slotConfigs.single, rect(1, 0, 700, 200, 200));
    });

    test('handle sudut mengubah ukuran, minimal 30 piksel dan tetap di dalam gambar', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 900).addDetected(white(100, 100, 200, 200));
      final id = state.slots.single.id;

      state = state.resize(id, SlotCorner.bottomRight, const Offset(50, -20));
      expect(state.slotConfigs.single, rect(1, 100, 100, 250, 180));

      state = state.resize(id, SlotCorner.topLeft, const Offset(400, -300));
      expect(state.slotConfigs.single, rect(1, 320, 0, 30, 280));
    });

    test('handle sudut lingkaran menjaga lebar sama dengan tinggi', () {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800).addCircle();
      final id = state.slots.single.id;

      state = state.resize(id, SlotCorner.bottomRight, const Offset(40, 20));
      final slot = state.slotConfigs.single;

      expect(slot.width, 198);
      expect(slot.height, 198);
      expect((slot.x, slot.y), (18, 18));
    });
  });

  test('membuka template lama memuat slot sesuai urutan dan tidak memilih apa pun', () {
    final state = EditorState.fromSlots(
      [rect(1, 10, 10, 100, 120), const SlotConfig(slotIndex: 2, shape: SlotShape.circle, x: 5, y: 200, width: 80, height: 90)],
      imageWidth: 300,
      imageHeight: 600,
    );

    expect(state.slotConfigs, [
      rect(1, 10, 10, 100, 120),
      const SlotConfig(slotIndex: 2, shape: SlotShape.circle, x: 5, y: 200, width: 80, height: 80),
    ]);
    expect(state.selectedId, isNull);
  });

  group('data simpan', () {
    test('nama wajib dan maksimal 20 karakter', () {
      expect(validateTemplateName('  '), 'Nama template wajib diisi sebelum menyimpan.');
      expect(validateTemplateName('a' * 21), 'Nama template maksimal 20 karakter.');
      expect(validateTemplateName('  Strip Pesta  '), isNull);
    });

    test('jumlah slot yang dikirim sama dengan isi daftar', () async {
      var state = EditorState.empty(imageWidth: 600, imageHeight: 1800)
          .addDetected(white(40, 50, 520, 400))
          .addDetected(white(40, 500, 520, 400))
          .addCircle();
      state = state.remove(state.slots.first.id).addRect();

      final input = state.toTemplateInput(
        name: '  Strip Pesta ',
        description: ' Untuk acara ',
        isOverlay: true,
        status: TemplateStatus.published,
        accessLevel: TemplateAccess.guest,
        background: Uint8List.fromList([1, 2, 3]),
        backgroundFilename: 'bingkai.png',
      );
      expect(input.name, 'Strip Pesta');
      expect(input.description, 'Untuk acara');
      expect(input.slotConfigs.map((slot) => slot.slotIndex), [1, 2, 3]);

      final api = FakeApi(token: 'jwt');
      api.reply({'id': 't1', 'name': 'Strip Pesta'}, 201);
      await TemplatesRepository(api.client).create(input);

      expect(api.field('slot'), '3');
      final sentSlots = jsonDecode(api.field('slotConfigs')!) as List;
      expect(sentSlots, hasLength(3));
      expect(sentSlots.map((slot) => (slot as Map)['slotIndex']), [1, 2, 3]);
      expect(api.field('isOverlay'), 'true');
      expect(api.field('status'), 'published');
      expect(api.field('accessLevel'), 'guest');
      expect(api.form.files.single.key, 'background');
    });
  });
}
