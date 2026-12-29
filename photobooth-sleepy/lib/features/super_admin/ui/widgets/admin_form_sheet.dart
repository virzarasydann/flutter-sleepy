import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/notice_banner.dart';

// Controller dibuang setelah sheet benar-benar tertutup karena animasi tutup masih memakainya.
typedef FormTexts = Map<String, TextEditingController>;

Future<bool> showAdminFormSheet({
  required BuildContext context,
  required String title,
  Map<String, String> texts = const {},
  required List<Widget> Function(BuildContext context, StateSetter setState, FormTexts texts) fields,
  required Future<String?> Function(FormTexts texts) onSave,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _AdminFormSheet(title: title, texts: texts, fields: fields, onSave: onSave),
  );
  return saved ?? false;
}

class _AdminFormSheet extends StatefulWidget {
  const _AdminFormSheet({required this.title, required this.texts, required this.fields, required this.onSave});

  final String title;
  final Map<String, String> texts;
  final List<Widget> Function(BuildContext context, StateSetter setState, FormTexts texts) fields;
  final Future<String?> Function(FormTexts texts) onSave;

  @override
  State<_AdminFormSheet> createState() => _AdminFormSheetState();
}

class _AdminFormSheetState extends State<_AdminFormSheet> {
  late final FormTexts _texts = {
    for (final entry in widget.texts.entries) entry.key: TextEditingController(text: entry.value),
  };
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in _texts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final error = await widget.onSave(_texts);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (_error != null) ...[
              NoticeBanner(message: _error!, variant: NoticeVariant.error),
              const SizedBox(height: 12),
            ],
            ...widget.fields(context, setState, _texts),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('admin-form-save'),
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<bool> confirmAdminAction({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Hapus',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

const formGap = SizedBox(height: 12);
