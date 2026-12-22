import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/role.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../../../shared/widgets/status_view.dart';
import '../../auth/presentation/session_provider.dart';
import '../../photobooth/data/result_io.dart';
import '../../templates/data/templates_repository.dart';
import '../../templates/domain/template.dart';
import '../data/background_picker.dart';
import '../domain/editor_state.dart';
import '../domain/slot_region_detect.dart';
import 'editor_providers.dart';
import 'template_labels.dart';
import 'widgets/editor_canvas.dart';
import 'widgets/slot_list_panel.dart';

/// Editor template untuk Admin dan Super Admin.
///
/// [templateId] null berarti template baru. [initial] adalah data template dari
/// daftar, supaya tidak perlu memuat ulang; bila kosong, template diambil dari server.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, this.templateId, this.initial});

  final String? templateId;
  final PhotoboothTemplate? initial;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _name = TextEditingController();
  final _description = TextEditingController();

  String? _templateId;
  bool _isOverlay = false;
  TemplateStatus _status = TemplateStatus.draft;
  TemplateAccess _access = TemplateAccess.user;

  ImageProvider? _backgroundImage;
  Uint8List? _backgroundBytes;
  String _backgroundFilename = 'background.png';
  // Background hanya diupload ulang bila diganti.
  bool _backgroundChanged = false;
  SlotDetectionImage? _detection;
  EditorState? _editor;

  bool _detectMode = true;
  bool _loading = false;
  bool _preparingImage = false;
  bool _detecting = false;
  bool _saving = false;
  Object? _loadError;
  (String, NoticeVariant)? _notice;

  bool get _isEditing => _templateId != null;

  bool get _isSuperAdmin => ref.read(sessionProvider).role == Role.superAdmin;

  @override
  void initState() {
    super.initState();
    _templateId = widget.templateId;
    if (_templateId != null) _loadTemplate();
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _loadTemplate() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final template = widget.initial ?? await ref.read(templatesRepositoryProvider).detail(_templateId!);
      final bytes = await ref.read(templateBackgroundLoaderProvider)(template.backgroundImageUrl);
      final image = await ref.read(editorImageToolsProvider).decode(bytes);
      if (!mounted) return;
      setState(() {
        _name.text = template.name;
        _description.text = template.description;
        _isOverlay = template.isOverlay;
        _status = template.status;
        _access = template.accessLevel;
        _useBackground(bytes, image, filename: _backgroundFilename, changed: false);
        _editor = EditorState.fromSlots(
          template.slotConfigs,
          imageWidth: image.originalWidth,
          imageHeight: image.originalHeight,
        );
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error is FormatException
            ? const ApiException(type: ApiErrorType.unknown, message: 'Gambar background template tidak dapat dibaca.')
            : error;
      });
    }
  }

  void _useBackground(Uint8List bytes, SlotDetectionImage image, {required String filename, required bool changed}) {
    _backgroundBytes = bytes;
    // Tampilan cukup memakai gambar yang diperkecil; koordinat slot tetap piksel asli.
    _backgroundImage = ResizeImage(MemoryImage(bytes), width: 1600, height: 1600, policy: ResizeImagePolicy.fit);
    _backgroundFilename = filename;
    _backgroundChanged = changed;
    _detection = image;
  }

  Future<void> _pickBackground() async {
    if (_editor?.slots.isNotEmpty ?? false) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Ganti gambar?'),
          content: const Text('Semua slot pada gambar lama akan dihapus.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Ganti Gambar')),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    final PickedBackground? picked;
    try {
      picked = await ref.read(backgroundPickerProvider)();
    } on BackgroundPickFailure catch (failure) {
      _showNotice(failure.message, NoticeVariant.error);
      return;
    } catch (_) {
      _showNotice('Galeri tidak dapat dibuka. Coba lagi.', NoticeVariant.error);
      return;
    }
    if (picked == null || !mounted) return;

    setState(() => _preparingImage = true);
    try {
      final image = await ref.read(editorImageToolsProvider).decode(picked.bytes);
      if (!mounted) return;
      setState(() {
        _useBackground(picked!.bytes, image, filename: picked.filename, changed: true);
        _editor = EditorState.empty(imageWidth: image.originalWidth, imageHeight: image.originalHeight);
        _notice = (
          'Ketuk area putih atau transparan pada gambar untuk membuat slot, atau tambah slot manual.',
          NoticeVariant.info,
        );
      });
    } on FormatException {
      _showNotice('Gambar tidak dapat dibaca. Pilih file PNG atau JPG.', NoticeVariant.error);
    } finally {
      if (mounted) setState(() => _preparingImage = false);
    }
  }

  Future<void> _onTapImage(Offset point) async {
    final editor = _editor;
    final image = _detection;
    if (editor == null) return;
    // Ketuk background di luar mode deteksi hanya melepas pilihan, seperti web.
    if (!_detectMode || image == null || _detecting) {
      setState(() => _editor = editor.select(null));
      return;
    }

    setState(() => _detecting = true);
    final result = await ref.read(editorImageToolsProvider).detect(image, point.dx, point.dy);
    if (!mounted) return;
    setState(() {
      _detecting = false;
      // Gambar sudah diganti selama deteksi berjalan: hasil lama diabaikan.
      if (!identical(image, _detection) || _editor == null) return;
      final rect = result.rect;
      if (rect != null) {
        _editor = _editor!.addDetected(rect);
        _notice = null;
        return;
      }
      _editor = _editor!.select(null);
      _notice = switch (result.failure) {
        SlotDetectFailure.tooLarge => (
            'Area putih terhubung ke tepi gambar. Ketuk di dalam kotak foto yang dibatasi bingkai, atau tambah slot manual.',
            NoticeVariant.error,
          ),
        SlotDetectFailure.tooSmall => ('Area yang diketuk terlalu kecil untuk dijadikan slot.', NoticeVariant.error),
        _ => ('Ketuk area putih atau transparan pada gambar untuk membuat slot.', NoticeVariant.info),
      };
    });
  }

  void _edit(EditorState Function(EditorState editor) change) {
    final editor = _editor;
    if (editor == null) return;
    setState(() => _editor = change(editor));
  }

  void _showNotice(String message, NoticeVariant variant) {
    if (!mounted) return;
    setState(() => _notice = (message, variant));
  }

  Future<void> _save() async {
    final editor = _editor;
    final bytes = _backgroundBytes;
    if (editor == null || bytes == null) {
      _showNotice('Pilih gambar background template terlebih dahulu.', NoticeVariant.error);
      return;
    }
    if (editor.slots.isEmpty) {
      _showNotice('Tambahkan minimal satu slot sebelum menyimpan.', NoticeVariant.error);
      return;
    }
    final nameError = validateTemplateName(_name.text);
    if (nameError != null) {
      _showNotice(nameError, NoticeVariant.error);
      return;
    }

    // Sama seperti web: status dan akses hanya diatur Super Admin.
    final superAdmin = _isSuperAdmin;
    final input = editor.toTemplateInput(
      name: _name.text,
      description: _description.text,
      isOverlay: _isOverlay,
      status: superAdmin ? _status : null,
      accessLevel: superAdmin ? _access : null,
      background: _backgroundChanged ? bytes : null,
      backgroundFilename: _backgroundFilename,
    );

    setState(() {
      _saving = true;
      _notice = null;
    });
    final repository = ref.read(templatesRepositoryProvider);
    try {
      final editing = _isEditing;
      final saved = editing ? await repository.update(_templateId!, input) : await repository.create(input);
      if (!mounted) return;
      refreshTemplateLists(ref.invalidate);
      setState(() {
        _templateId = saved.id.isEmpty ? _templateId : saved.id;
        _backgroundChanged = false;
        _status = saved.status;
        _access = saved.accessLevel;
        _notice = (
          editing
              ? 'Template "${saved.name}" berhasil diperbarui.'
              : 'Template "${saved.name}" tersimpan sebagai ${saved.status.name}.',
          NoticeVariant.success,
        );
      });
    } catch (error) {
      final message = error is ApiException ? error.message : 'Terjadi kesalahan pada server.';
      _showNotice('Gagal menyimpan template: $message', NoticeVariant.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final superAdmin = ref.watch(sessionProvider.select((session) => session.role == Role.superAdmin));
    final title = _isEditing ? 'Edit Template' : 'Editor Template';

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: StatusView.error(_loadError!, onRetry: _loadTemplate),
      );
    }

    final editor = _editor;
    final busy = _preparingImage || _detecting || _saving;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: superAdmin ? 'Kelola Template' : 'Template Saya',
            icon: const Icon(Icons.view_list_outlined),
            onPressed: () => context.go(superAdmin ? RoutePaths.manageTemplates : RoutePaths.myTemplates),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              key: const Key('editor-save'),
              onPressed: _saving || editor == null ? null : _save,
              icon: _saving
                  ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
            ),
          ),
        ],
      ),
      body: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            _Toolbar(
              hasImage: editor != null,
              detectMode: _detectMode,
              onPick: _preparingImage ? null : _pickBackground,
              onDetectMode: (value) => setState(() => _detectMode = value),
              onAddRect: () => _edit((editor) => editor.addRect()),
              onAddCircle: () => _edit((editor) => editor.addCircle()),
            ),
            if (busy) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
            if (_notice case (final message, final variant))
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: NoticeBanner(message: message, variant: variant),
              ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: editor == null || _backgroundImage == null
                    ? _EmptyCanvas(onPick: _preparingImage ? null : _pickBackground)
                    : EditorCanvas(
                        background: _backgroundImage!,
                        editor: editor,
                        onTapImage: _onTapImage,
                        onSelect: (id) => _edit((editor) => editor.select(id)),
                        onMove: (id, delta) => _edit((editor) => editor.move(id, delta)),
                        onResize: (id, corner, delta) => _edit((editor) => editor.resize(id, corner, delta)),
                        onGestureEnd: (id) => _edit((editor) => editor.settle(id)),
                      ),
              ),
            ),
            const Divider(height: 1),
            TabBar(
              tabs: [
                Tab(text: 'Slot (${editor?.slots.length ?? 0})'),
                const Tab(text: 'Detail'),
              ],
            ),
            Expanded(
              flex: 4,
              child: TabBarView(
                children: [
                  SlotListPanel(
                    editor: editor,
                    onSelect: (id) => _edit((editor) => editor.select(id)),
                    onDuplicate: (id) => _edit((editor) => editor.duplicate(id)),
                    onRemove: (id) => _edit((editor) => editor.remove(id)),
                  ),
                  _DetailsForm(
                    name: _name,
                    description: _description,
                    isOverlay: _isOverlay,
                    onOverlay: (value) => setState(() => _isOverlay = value),
                    superAdmin: superAdmin,
                    status: _status,
                    onStatus: (value) => setState(() => _status = value),
                    access: _access,
                    onAccess: (value) => setState(() => _access = value),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.hasImage,
    required this.detectMode,
    required this.onPick,
    required this.onDetectMode,
    required this.onAddRect,
    required this.onAddCircle,
  });

  final bool hasImage;
  final bool detectMode;
  final VoidCallback? onPick;
  final ValueChanged<bool> onDetectMode;
  final VoidCallback onAddRect;
  final VoidCallback onAddCircle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: [
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.image_outlined),
            label: Text(hasImage ? 'Ganti Gambar' : 'Pilih Gambar'),
          ),
          const SizedBox(width: 8),
          FilterChip(
            key: const Key('detect-mode'),
            label: const Text('Deteksi Otomatis'),
            avatar: const Icon(Icons.auto_fix_high_outlined, size: 18),
            selected: detectMode,
            onSelected: hasImage ? onDetectMode : null,
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: hasImage ? onAddRect : null,
            icon: const Icon(Icons.crop_square),
            label: const Text('Kotak'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: hasImage ? onAddCircle : null,
            icon: const Icon(Icons.circle_outlined),
            label: const Text('Bulat'),
          ),
        ],
      ),
    );
  }
}

class _EmptyCanvas extends StatelessWidget {
  const _EmptyCanvas({required this.onPick});

  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    // Bisa digulir supaya tidak terpotong di layar pendek (landscape, keyboard terbuka).
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_photo_alternate_outlined, size: 56, color: AppColors.moss),
            const SizedBox(height: 12),
            const Text(
              'Pilih gambar bingkai, lalu atur posisi slot foto dengan cara digeser.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Pilih Gambar Template'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailsForm extends StatelessWidget {
  const _DetailsForm({
    required this.name,
    required this.description,
    required this.isOverlay,
    required this.onOverlay,
    required this.superAdmin,
    required this.status,
    required this.onStatus,
    required this.access,
    required this.onAccess,
  });

  final TextEditingController name;
  final TextEditingController description;
  final bool isOverlay;
  final ValueChanged<bool> onOverlay;
  final bool superAdmin;
  final TemplateStatus status;
  final ValueChanged<TemplateStatus> onStatus;
  final TemplateAccess access;
  final ValueChanged<TemplateAccess> onAccess;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          key: const Key('template-name'),
          controller: name,
          maxLength: maxTemplateNameLength,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Nama Template', hintText: 'Contoh: Midnight Party'),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('template-description'),
          controller: description,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Deskripsi'),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          key: const Key('template-overlay'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Bingkai overlay di atas foto (PNG transparan)'),
          value: isOverlay,
          onChanged: onOverlay,
        ),
        if (superAdmin) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<TemplateStatus>(
            key: const Key('template-status'),
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [
              for (final value in TemplateStatus.values)
                DropdownMenuItem(value: value, child: Text(templateStatusLabel(value))),
            ],
            onChanged: (value) => value == null ? null : onStatus(value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<TemplateAccess>(
            key: const Key('template-access'),
            initialValue: access,
            decoration: const InputDecoration(labelText: 'Akses Pengguna'),
            items: [
              for (final value in TemplateAccess.values)
                DropdownMenuItem(value: value, child: Text(templateAccessLabel(value))),
            ],
            onChanged: (value) => value == null ? null : onAccess(value),
          ),
        ] else
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Status dan akses template diatur oleh Super Admin.',
              style: TextStyle(color: AppColors.muted, fontSize: 13),
            ),
          ),
      ],
    );
  }
}
