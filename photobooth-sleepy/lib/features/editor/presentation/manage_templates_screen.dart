import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/route_paths.dart';
import 'editor_providers.dart';
import 'widgets/template_admin_list.dart';

/// Pengelolaan semua template untuk Super Admin: edit, ubah status dan akses, hapus.
class ManageTemplatesScreen extends StatelessWidget {
  const ManageTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Template')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.editor),
        icon: const Icon(Icons.add),
        label: const Text('Template Baru'),
      ),
      body: TemplateAdminList(provider: manageTemplatesProvider, canManage: true),
    );
  }
}
