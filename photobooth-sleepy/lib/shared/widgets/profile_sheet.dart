import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/route_paths.dart';
import '../../core/theme/app_theme.dart';
import '../../features/auth/presentation/session_provider.dart';

Future<void> showProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: AppColors.white,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => _ProfileSheet(rootContext: context),
  );
}

class _ProfileSheet extends ConsumerWidget {
  const _ProfileSheet({required this.rootContext});

  final BuildContext rootContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.user;
    final rawName = user?.name.trim() ?? '';
    final name = rawName.isEmpty ? 'Pengguna' : rawName;
    final initials = name
        .split(' ')
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word[0].toUpperCase())
        .join();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!session.isLoggedIn) ...[
              const Text(
                'Akun Member',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.ink),
              ),
              const SizedBox(height: 6),
              const Text(
                'Masuk untuk menyimpan hasil foto ke galeri akun dan membuka template member.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  rootContext.go(RoutePaths.login);
                },
                child: const Text('Masuk'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  rootContext.go(RoutePaths.register);
                },
                child: const Text('Daftar Akun'),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(color: AppColors.moss, shape: BoxShape.circle),
                      alignment: Alignment.center,
                      child: Text(
                        initials,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (user != null && user.email.isNotEmpty)
                            Text(
                              user.email,
                              style: const TextStyle(fontSize: 12, color: AppColors.muted),
                              overflow: TextOverflow.ellipsis,
                            ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.paleGray,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              session.role.label,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.moss),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.sell_outlined, color: AppColors.moss),
                title: const Text('Paket Sewa'),
                trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                onTap: () {
                  Navigator.of(context).pop();
                  rootContext.push(RoutePaths.packages);
                },
              ),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.info_outline, color: AppColors.moss),
                title: const Text('Tentang Aplikasi'),
                trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
                onTap: () {
                  Navigator.of(context).pop();
                  rootContext.push(RoutePaths.about);
                },
              ),
              const Divider(height: 20),
              OutlinedButton.icon(
                key: const Key('profile-logout-button'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.terracotta,
                  iconColor: AppColors.terracotta,
                  side: const BorderSide(color: AppColors.terracotta, width: 1.5),
                ),
                onPressed: () async {
                  final notifier = ref.read(sessionProvider.notifier);
                  Navigator.of(context).pop();
                  await notifier.logout();
                  if (rootContext.mounted) rootContext.go(RoutePaths.home);
                },
                icon: const Icon(Icons.logout),
                label: const Text('Keluar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
