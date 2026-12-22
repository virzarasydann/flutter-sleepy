import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../templates/domain/slot_config.dart';
import '../../domain/editor_state.dart';

/// Daftar slot dengan nomor, bentuk, dan koordinat piksel asli, seperti panel web.
class SlotListPanel extends StatelessWidget {
  const SlotListPanel({
    super.key,
    required this.editor,
    required this.onSelect,
    required this.onDuplicate,
    required this.onRemove,
  });

  final EditorState? editor;
  final ValueChanged<int> onSelect;
  final ValueChanged<int> onDuplicate;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final slots = editor?.slots ?? const <EditorSlot>[];
    if (slots.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Belum ada slot. Pilih gambar dulu, lalu ketuk area putih atau transparan '
          'pada gambar, atau pakai tombol Kotak dan Bulat di atas.',
          style: TextStyle(color: AppColors.muted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: slots.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final slot = slots[index];
        final number = index + 1;
        final selected = slot.id == editor!.selectedId;
        return Material(
          key: Key('slot-row-$number'),
          color: selected ? const Color(0xFFFFF3D6) : AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: selected ? AppColors.forest : AppColors.line, width: selected ? 2 : 1),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelect(slot.id),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Slot $number · ${slot.shape == SlotShape.circle ? 'Bulat' : 'Kotak'}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'x ${slot.x.round()} · y ${slot.y.round()} · ${slot.width.round()}×${slot.height.round()}',
                          style: const TextStyle(color: AppColors.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('slot-duplicate-$number'),
                    tooltip: 'Duplikat',
                    icon: const Icon(Icons.copy_outlined),
                    onPressed: () => onDuplicate(slot.id),
                  ),
                  IconButton(
                    key: Key('slot-delete-$number'),
                    tooltip: 'Hapus',
                    color: AppColors.danger,
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => onRemove(slot.id),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
