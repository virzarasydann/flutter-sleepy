import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../../auth/domain/app_user.dart';
import '../data/demo_ai_logs.dart';
import '../domain/ai_log.dart';
import 'super_admin_providers.dart';
import 'widgets/admin_page.dart';

/// Riwayat percakapan pengguna dengan AI, hanya dibaca Super Admin.
class HistoryLogScreen extends ConsumerStatefulWidget {
  const HistoryLogScreen({super.key});

  @override
  ConsumerState<HistoryLogScreen> createState() => _HistoryLogScreenState();
}

class _HistoryLogScreenState extends ConsumerState<HistoryLogScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(aiLogsProvider);
    // Nama pengguna pelengkap saja: bila gagal dimuat, log tetap tampil.
    final users = ref.watch(usersProvider);
    final names = {
      if (AppConfig.demoLogAi) ...demoUserNames,
      for (final user in users.value ?? const <AppUser>[]) user.id: user.name,
    };
    String nameOf(String? userId) => names[userId] ?? 'Pengguna tidak dikenal';

    return AdminPage<List<AiLog>>(
      title: 'Riwayat Log AI',
      description: 'Pantau inputan pengguna ke AI dan respon AI yang ditampilkan ke pengguna.',
      data: logs,
      onRetry: () => ref.invalidate(aiLogsProvider),
      onRefresh: () async {
        ref.invalidate(usersProvider);
        ref.invalidate(aiLogsProvider);
        await ref.read(aiLogsProvider.future);
      },
      onSearch: (value) => setState(() => _query = value.trim().toLowerCase()),
      searchHint: 'Cari isi percakapan atau nama',
      notice: AppConfig.demoLogAi
          ? ('Data contoh untuk demo.', NoticeVariant.info)
          : users.hasError
              ? ('Nama pengguna gagal dimuat, sementara ditampilkan "Pengguna tidak dikenal".', NoticeVariant.info)
              : null,
      emptyText: _query.isEmpty ? 'Belum ada data.' : 'Log tidak ditemukan.',
      stats: (list) => [
        AdminStat('TOTAL LOG', 'Total percakapan dengan AI', list.length),
        AdminStat('PENGGUNA', 'Pengguna yang pernah chat AI', list.map((log) => log.userId).toSet().length),
      ],
      items: (list) {
        // Terbaru di atas, sama seperti web.
        final sorted = [...list]..sort((a, b) {
            final left = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            final right = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
            return right.compareTo(left);
          });
        return [
          for (final log in sorted)
            if (_query.isEmpty ||
                log.prompt.toLowerCase().contains(_query) ||
                log.responses.toLowerCase().contains(_query) ||
                nameOf(log.userId).toLowerCase().contains(_query))
              _LogTile(log: log, userName: nameOf(log.userId)),
        ];
      },
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.log, required this.userName});

  final AiLog log;
  final String userName;

  @override
  Widget build(BuildContext context) {
    final createdAt = log.createdAt;
    return Card(
      key: Key('log-row-${log.id}'),
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(userName, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (createdAt != null)
                Text(_time(createdAt), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 4),
              Text('"${log.prompt}"', maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(
                log.responses,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _time(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${formatTanggal(local)}, ${two(local.hour)}:${two(local.minute)}';
  }

  void _showDetail(BuildContext context) {
    final createdAt = log.createdAt;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Detail Log AI', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              [userName, if (createdAt != null) _time(createdAt)].join(' · '),
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            const Text('INPUT KE AI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.muted)),
            const SizedBox(height: 4),
            SelectableText(log.prompt),
            const SizedBox(height: 16),
            const Text('RESPON AI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.muted)),
            const SizedBox(height: 4),
            SelectableText(log.responses),
          ],
        ),
      ),
    );
  }
}
