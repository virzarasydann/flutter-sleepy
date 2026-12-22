import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/role.dart';
import '../../../core/router/route_paths.dart';
import '../../auth/presentation/session_provider.dart';
import 'editor_providers.dart';
import 'widgets/template_admin_list.dart';

/// "Template Saya" untuk Admin: daftar template, edit, dan hapus template draft.
class MyTemplatesScreen extends ConsumerWidget {
  const MyTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final superAdmin = ref.watch(sessionProvider.select((session) => session.role == Role.superAdmin));
    return Scaffold(
      appBar: AppBar(title: const Text('Template Saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.editor),
        icon: const Icon(Icons.add),
        label: const Text('Template Baru'),
      ),
      body: TemplateAdminList(provider: myTemplatesProvider, canManage: superAdmin),
    );
  }
}
