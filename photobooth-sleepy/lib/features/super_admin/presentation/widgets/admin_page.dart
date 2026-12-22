import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/notice_banner.dart';
import '../../../../shared/widgets/status_view.dart';

/// Angka ringkasan di atas daftar, seperti kartu statistik di web.
class AdminStat {
  const AdminStat(this.title, this.description, this.value);

  final String title;
  final String description;
  final int value;
}

/// Kerangka semua layar pengelolaan Super Admin: judul, keterangan, statistik,
/// pencarian, filter, pesan, dan daftar. Data dimuat dari [data].
class AdminPage<T> extends StatelessWidget {
  const AdminPage({
    super.key,
    required this.title,
    required this.data,
    required this.onRetry,
    required this.onRefresh,
    required this.items,
    this.description,
    this.stats,
    this.onAdd,
    this.addLabel = 'Tambah',
    this.onSearch,
    this.searchHint = 'Cari...',
    this.filter,
    this.notice,
    this.emptyText = 'Belum ada data.',
  });

  final String title;
  final AsyncValue<T> data;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;

  /// Baris daftar dari data yang sudah dimuat (sudah disaring pencarian).
  final List<Widget> Function(T data) items;
  final String? description;
  final List<AdminStat> Function(T data)? stats;
  final VoidCallback? onAdd;
  final String addLabel;
  final ValueChanged<String>? onSearch;
  final String searchHint;
  final Widget? filter;

  /// Pesan hasil aksi terakhir, misalnya gagal menghapus.
  final (String, NoticeVariant)? notice;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: onAdd == null
          ? null
          : FloatingActionButton.extended(
              key: const Key('admin-add'),
              onPressed: data.hasValue ? onAdd : null,
              icon: const Icon(Icons.add),
              label: Text(addLabel),
            ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => StatusView.error(error, onRetry: onRetry),
        data: (value) {
          final rows = items(value);
          return RefreshIndicator(
            onRefresh: onRefresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                if (description != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(description!, style: const TextStyle(color: AppColors.muted)),
                  ),
                if (stats != null) _StatsRow(stats: stats!(value)),
                if (onSearch != null || filter != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        if (onSearch != null)
                          Expanded(
                            child: TextField(
                              key: const Key('admin-search'),
                              onChanged: onSearch,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search),
                                hintText: searchHint,
                                isDense: true,
                              ),
                            ),
                          ),
                        if (onSearch != null && filter != null) const SizedBox(width: 8),
                        ?filter,
                      ],
                    ),
                  ),
                if (notice case (final message, final variant))
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: NoticeBanner(message: message, variant: variant),
                  ),
                const SizedBox(height: 12),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(emptyText, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
                  )
                else
                  for (final row in rows) Padding(padding: const EdgeInsets.only(bottom: 10), child: row),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<AdminStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < stats.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Container(
              key: Key('stat-${stats[i].title}'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stats[i].title,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${stats[i].value}',
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.forest),
                  ),
                  Text(stats[i].description, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Satu baris daftar pengelolaan: judul, keterangan, switch status opsional, dan aksi.
class AdminRow extends StatelessWidget {
  const AdminRow({
    super.key,
    required this.title,
    required this.lines,
    this.trailingTitle,
    this.active,
    this.onActiveChanged,
    this.activeKey,
    this.onEdit,
    this.editKey,
    this.onDelete,
    this.deleteKey,
    this.onTap,
  });

  final String title;
  final List<String> lines;
  final Widget? trailingTitle;

  /// Null berarti baris ini tidak punya switch status.
  final bool? active;

  /// Null membuat switch terkunci.
  final ValueChanged<bool>? onActiveChanged;
  final Key? activeKey;
  final VoidCallback? onEdit;
  final Key? editKey;
  final VoidCallback? onDelete;
  final Key? deleteKey;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
                        if (trailingTitle != null) ...[const SizedBox(width: 6), trailingTitle!],
                      ],
                    ),
                    for (final line in lines)
                      Text(line, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  ],
                ),
              ),
              if (active != null) Switch(key: activeKey, value: active!, onChanged: onActiveChanged),
              if (onEdit != null)
                IconButton(key: editKey, tooltip: 'Edit', icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
              if (onDelete != null)
                IconButton(
                  key: deleteKey,
                  tooltip: 'Hapus',
                  color: AppColors.danger,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Label kecil di samping judul baris, misalnya "Role sistem" atau badge menu.
class AdminTag extends StatelessWidget {
  const AdminTag(this.label, {super.key, this.color = AppColors.mist});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.forest)),
    );
  }
}
