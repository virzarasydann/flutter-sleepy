import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/notice_banner.dart';
import '../../auth/domain/app_user.dart';
import '../../auth/presentation/session_provider.dart';
import '../data/admin_repository.dart';
import '../domain/role_item.dart';
import 'super_admin_providers.dart';
import 'widgets/admin_form_sheet.dart';
import 'widgets/admin_page.dart';

/// Manajemen Akun: daftar user beserta role-nya, tambah, edit, status aktif, hapus.
class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  String _query = '';
  (String, NoticeVariant)? _notice;
  String? _busyId;

  AdminRepository get _repository => ref.read(adminRepositoryProvider);

  void _reload() {
    ref.invalidate(usersProvider);
    ref.invalidate(rolesProvider);
  }

  String _roleName(List<RoleItem> roles, String? idRole) {
    for (final role in roles) {
      if (role.id == idRole) return role.name;
    }
    return 'Role tidak ditemukan';
  }

  Future<void> _setActive(AppUser user, bool active) async {
    setState(() {
      _busyId = user.id;
      _notice = null;
    });
    try {
      await _repository.updateUser(user.id, isActive: active);
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal mengubah status akun "${user.name}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() => _busyId = null);
    ref.invalidate(usersProvider);
  }

  Future<void> _delete(AppUser user) async {
    final confirmed = await confirmAdminAction(
      context: context,
      title: 'Hapus akun?',
      message: 'Akun "${user.name}" (${user.email}) akan dihapus permanen.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _notice = null);
    try {
      await _repository.deleteUser(user.id);
      _notice = ('Akun "${user.name}" berhasil dihapus.', NoticeVariant.success);
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal menghapus akun "${user.name}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() {});
    ref.invalidate(usersProvider);
  }

  Future<void> _openForm(List<RoleItem> roles, {AppUser? user}) async {
    final adding = user == null;
    // Role Super Admin tidak bisa diubah dari sini; pilihannya hanya Admin dan User.
    final lockedRole = !adding && _roleName(roles, user.idRole) == 'Super Admin';
    final choices = roles.where((role) => assignableRoleNames.contains(role.name)).toList();
    String? idRole = user?.idRole ??
        choices.where((role) => role.name == 'User').firstOrNull?.id ??
        choices.firstOrNull?.id;

    final saved = await showAdminFormSheet(
      context: context,
      title: adding ? 'Tambah Akun' : 'Edit Akun',
      texts: {'name': user?.name ?? '', 'email': user?.email ?? '', 'password': ''},
      fields: (context, setState, texts) => [
        TextField(
          key: const Key('user-name'),
          controller: texts['name'],
          maxLength: 20,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          decoration: const InputDecoration(labelText: 'Nama Akun'),
        ),
        TextField(
          key: const Key('user-email'),
          controller: texts['email'],
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        formGap,
        TextField(
          key: const Key('user-password'),
          controller: texts['password'],
          obscureText: true,
          decoration: InputDecoration(
            labelText: 'Password',
            hintText: adding ? 'Masukkan password...' : 'Kosongkan jika tidak diubah...',
          ),
        ),
        formGap,
        DropdownButtonFormField<String>(
          key: const Key('user-role'),
          isExpanded: true,
          initialValue: idRole,
          decoration: const InputDecoration(labelText: 'Role'),
          items: [
            if (lockedRole) DropdownMenuItem(value: idRole, child: Text(_roleName(roles, idRole))),
            for (final role in choices) DropdownMenuItem(value: role.id, child: Text(role.name)),
          ],
          onChanged: lockedRole ? null : (value) => setState(() => idRole = value),
        ),
        const SizedBox(height: 6),
        const Text(
          'Pilihan role yang bisa diberikan hanya Admin dan User. Jika role diubah, pengguna perlu login ulang.',
          style: TextStyle(fontSize: 12),
        ),
      ],
      onSave: (texts) async {
        final nameValue = texts['name']!.text.trim();
        final emailValue = texts['email']!.text.trim();
        final passwordValue = texts['password']!.text;
        if (nameValue.isEmpty || emailValue.isEmpty) return 'Nama dan Email tidak boleh kosong.';
        if (nameValue.length > 20) return 'Nama akun maksimal 20 karakter.';
        if (adding && passwordValue.length < 6) {
          return 'Password awal wajib diisi minimal 6 karakter saat menambah akun.';
        }
        if (!adding && passwordValue.isNotEmpty && passwordValue.length < 6) return 'Password baru minimal 6 karakter.';
        try {
          if (adding) {
            await _repository.createUser(name: nameValue, email: emailValue, password: passwordValue, idRole: idRole ?? '');
          } else {
            await _repository.updateUser(
              user.id,
              name: nameValue,
              email: emailValue,
              password: passwordValue,
              // Role hanya dikirim bila memang diganti.
              idRole: !lockedRole && idRole != user.idRole ? idRole : null,
            );
          }
          return null;
        } catch (error) {
          return serverMessage(error, 'Gagal menyimpan data akun ke server.');
        }
      },
    );
    if (saved && mounted) {
      setState(() => _notice = null);
      ref.invalidate(usersProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(usersProvider);
    final roles = ref.watch(rolesProvider);
    final selfId = ref.watch(sessionProvider.select((session) => session.user?.id));
    // Daftar akun butuh daftar role untuk menampilkan nama role.
    final data = switch ((users, roles)) {
      (AsyncData(value: final u), AsyncData(value: final r)) => AsyncData((u, r)),
      (AsyncError(:final error, :final stackTrace), _) || (_, AsyncError(:final error, :final stackTrace)) =>
        AsyncError<(List<AppUser>, List<RoleItem>)>(error, stackTrace),
      _ => const AsyncLoading<(List<AppUser>, List<RoleItem>)>(),
    };

    return AdminPage<(List<AppUser>, List<RoleItem>)>(
      title: 'Manajemen Akun',
      description: 'Kelola data akun pengguna, admin, dan superadmin untuk Photobooth. Setelah role akun diubah '
          '(misalnya dinaikkan ke Admin), pengguna perlu login ulang agar hak akses barunya berlaku.',
      data: data,
      onRetry: _reload,
      onRefresh: () async {
        _reload();
        await ref.read(usersProvider.future);
      },
      onAdd: () => _openForm(data.value!.$2),
      onSearch: (value) => setState(() => _query = value.trim().toLowerCase()),
      searchHint: 'Cari nama atau email',
      notice: _notice,
      emptyText: 'Tidak ada data akun.',
      stats: (value) => [
        AdminStat('TOTAL PENGGUNA', 'Total akun yang terdaftar', value.$1.length),
        AdminStat('AKUN AKTIF', 'Dapat login & sesi photobooth', value.$1.where((user) => user.isActive).length),
      ],
      items: (value) {
        final (list, roleList) = value;
        return [
          for (final user in list)
            if (_query.isEmpty ||
                user.name.toLowerCase().contains(_query) ||
                user.email.toLowerCase().contains(_query))
              _userRow(user, roleList, isSelf: user.id == selfId),
        ];
      },
    );
  }

  Widget _userRow(AppUser user, List<RoleItem> roles, {required bool isSelf}) {
    final roleName = _roleName(roles, user.idRole);
    final superAdmin = roleName == 'Super Admin';
    return AdminRow(
      key: Key('user-row-${user.id}'),
      title: user.name,
      trailingTitle: isSelf ? const AdminTag('Akun kamu') : null,
      lines: [user.email, '$roleName · ${user.isActive ? 'Aktif' : 'Nonaktif'}'],
      active: user.isActive,
      activeKey: Key('user-active-${user.id}'),
      // Akun sendiri tidak bisa dinonaktifkan supaya Super Admin tidak mengunci dirinya.
      onActiveChanged: isSelf || _busyId == user.id ? null : (value) => _setActive(user, value),
      editKey: Key('user-edit-${user.id}'),
      onEdit: () => _openForm(roles, user: user),
      deleteKey: Key('user-delete-${user.id}'),
      onDelete: superAdmin ? null : () => _delete(user),
    );
  }
}
