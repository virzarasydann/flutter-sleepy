import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../data/admin_repository.dart';
import '../domain/role_item.dart';
import 'super_admin_providers.dart';
import 'widgets/admin_form_sheet.dart';
import 'widgets/admin_page.dart';

const _allStatuses = 'Semua status';

/// Manajemen Role & Hak Akses. Role sistem (Super Admin, Admin, User) namanya dikunci
/// dan tidak bisa dihapus, karena dipakai guard backend dan token.
class RolesScreen extends ConsumerStatefulWidget {
  const RolesScreen({super.key});

  @override
  ConsumerState<RolesScreen> createState() => _RolesScreenState();
}

class _RolesScreenState extends ConsumerState<RolesScreen> {
  String _query = '';
  String _status = _allStatuses;
  (String, NoticeVariant)? _notice;
  String? _busyId;

  AdminRepository get _repository => ref.read(adminRepositoryProvider);

  Future<void> _setActive(RoleItem role, bool active) async {
    setState(() {
      _busyId = role.id;
      _notice = null;
    });
    try {
      await _repository.updateRole(role.id, status: active ? RoleItem.activeStatus : RoleItem.inactiveStatus);
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal mengubah status role "${role.name}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() => _busyId = null);
    ref.invalidate(rolesProvider);
  }

  Future<void> _delete(RoleItem role) async {
    final confirmed = await confirmAdminAction(
      context: context,
      title: 'Hapus role?',
      message: 'Role "${role.name}" akan dihapus permanen.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _notice = null);
    try {
      await _repository.deleteRole(role.id);
      _notice = ('Role "${role.name}" berhasil dihapus.', NoticeVariant.success);
    } catch (error) {
      // Server menjawab 500 bila role masih dipakai akun; pesan aslinya tidak membantu.
      final inUse = error is ApiException && error.type == ApiErrorType.server;
      _notice = (
        inUse
            ? 'Role "${role.name}" tidak dapat dihapus. Pastikan tidak ada akun yang masih memakai role ini.'
            : serverMessage(error, 'Gagal menghapus role "${role.name}".'),
        NoticeVariant.error,
      );
    }
    if (!mounted) return;
    setState(() {});
    ref.invalidate(rolesProvider);
  }

  Future<void> _openForm({RoleItem? role}) async {
    final adding = role == null;
    final locked = !adding && systemRoleNames.contains(role.name);
    var status = role?.status ?? RoleItem.activeStatus;

    final saved = await showAdminFormSheet(
      context: context,
      title: adding ? 'Tambah Role' : 'Edit Role',
      texts: {'name': role?.name ?? ''},
      fields: (context, setState, texts) => [
        TextField(
          key: const Key('role-name'),
          controller: texts['name'],
          enabled: !locked,
          maxLength: 20,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          decoration: const InputDecoration(labelText: 'Nama Role'),
        ),
        if (locked)
          Text(
            'Nama role sistem (${systemRoleNames.join(', ')}) dikunci agar kecocokan hak akses dan token tetap aman.',
            style: const TextStyle(fontSize: 12),
          ),
        formGap,
        DropdownButtonFormField<String>(
          key: const Key('role-status'),
          isExpanded: true,
          initialValue: status,
          decoration: const InputDecoration(labelText: 'Status Role'),
          items: const [
            DropdownMenuItem(value: RoleItem.activeStatus, child: Text(RoleItem.activeStatus)),
            DropdownMenuItem(value: RoleItem.inactiveStatus, child: Text(RoleItem.inactiveStatus)),
          ],
          onChanged: (value) => setState(() => status = value ?? status),
        ),
      ],
      onSave: (texts) async {
        final name = texts['name']!.text.trim();
        if (name.isEmpty) return 'Nama Role tidak boleh kosong.';
        try {
          if (adding) {
            await _repository.createRole(name: name, status: status);
          } else {
            // Nama role sistem tidak ikut dikirim.
            await _repository.updateRole(role.id, name: locked ? null : name, status: status);
          }
          return null;
        } catch (error) {
          return serverMessage(error, 'Gagal menyimpan data role ke server.');
        }
      },
    );
    if (saved && mounted) {
      setState(() => _notice = null);
      ref.invalidate(rolesProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = ref.watch(rolesProvider);

    return AdminPage<List<RoleItem>>(
      title: 'Manajemen Role',
      description: 'Manajemen Role & Hak Akses. Role sistem tidak bisa dihapus dan namanya dikunci.',
      data: roles,
      onRetry: () => ref.invalidate(rolesProvider),
      onRefresh: () => ref.refresh(rolesProvider.future),
      onAdd: _openForm,
      addLabel: 'Tambah Role',
      onSearch: (value) => setState(() => _query = value.trim().toLowerCase()),
      searchHint: 'Cari nama role',
      filter: DropdownButton<String>(
        key: const Key('admin-status-filter'),
        value: _status,
        items: const [
          DropdownMenuItem(value: _allStatuses, child: Text(_allStatuses)),
          DropdownMenuItem(value: RoleItem.activeStatus, child: Text(RoleItem.activeStatus)),
          DropdownMenuItem(value: RoleItem.inactiveStatus, child: Text(RoleItem.inactiveStatus)),
        ],
        onChanged: (value) => setState(() => _status = value ?? _allStatuses),
      ),
      notice: _notice,
      emptyText: 'Tidak ada data role.',
      stats: (list) => [
        AdminStat('TOTAL ROLE', 'Total role yang ada', list.length),
        AdminStat('ROLE AKTIF', 'Dapat login & sesi photobooth', list.where((role) => role.isActive).length),
      ],
      items: (list) => [
        for (final role in list)
          if ((_query.isEmpty || role.name.toLowerCase().contains(_query)) &&
              (_status == _allStatuses || role.status == _status))
            _roleRow(role),
      ],
    );
  }

  Widget _roleRow(RoleItem role) {
    final system = systemRoleNames.contains(role.name);
    return AdminRow(
      key: Key('role-row-${role.id}'),
      title: role.name,
      trailingTitle: system ? const AdminTag('Role sistem') : null,
      lines: [role.status],
      active: role.isActive,
      activeKey: Key('role-active-${role.id}'),
      onActiveChanged: _busyId == role.id ? null : (value) => _setActive(role, value),
      editKey: Key('role-edit-${role.id}'),
      onEdit: () => _openForm(role: role),
      deleteKey: Key('role-delete-${role.id}'),
      onDelete: system ? null : () => _delete(role),
    );
  }
}
