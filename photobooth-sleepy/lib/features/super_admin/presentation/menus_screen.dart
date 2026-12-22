import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/menu_route_map.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/menu_item.dart';
import '../../../shared/widgets/app_shell.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../data/admin_repository.dart';
import '../domain/role_item.dart';
import 'super_admin_providers.dart';
import 'widgets/admin_form_sheet.dart';
import 'widgets/admin_page.dart';

/// Path route web yang bisa dipilih untuk menu, sama dengan daftar route di router web
/// (tanpa parameter, tanpa halaman khusus tamu).
const webMenuPaths = [
  '/',
  '/about',
  '/admin',
  '/capture',
  '/editor',
  '/galeri',
  '/management-paket',
  '/manajemen-akun',
  '/manajemen-menu',
  '/member',
  '/paket-view',
  '/photobooth/guest',
  '/riwayat',
  '/role',
  '/superadmin',
  '/test',
  '/user',
];

/// Pilihan ikon menu, sama dengan form web.
const menuIconOptions = {
  'camera': 'Kamera (camera)',
  'galeri': 'Galeri (galeri)',
  'paket': 'Paket (paket)',
  'editor': 'Editor (editor)',
  'akun': 'Akun (akun)',
  'role': 'Role (role)',
  'riwayat': 'Riwayat (riwayat)',
  'menu': 'Menu (menu)',
};

String sectionLabel(MenuSection section) => switch (section) {
      MenuSection.utama => 'Menu Utama',
      MenuSection.admin => 'Fitur Premium',
      MenuSection.superadmin => 'Super Admin',
    };

final _menuCode = RegExp(r'^[a-z0-9_]+$');

/// Manajemen Menu: menu sidebar per role. Mengubah menu hanya mengubah navigasi,
/// akses halaman dan API tetap diatur role.
class MenusScreen extends ConsumerStatefulWidget {
  const MenusScreen({super.key});

  @override
  ConsumerState<MenusScreen> createState() => _MenusScreenState();
}

class _MenusScreenState extends ConsumerState<MenusScreen> {
  String _query = '';
  (String, NoticeVariant)? _notice;
  String? _busyId;

  AdminRepository get _repository => ref.read(adminRepositoryProvider);

  // Navigasi aplikasi ikut dimuat ulang supaya perubahan menu langsung terlihat.
  void _menusChanged() {
    ref.invalidate(menusProvider);
    ref.invalidate(myMenusProvider);
  }

  String _roleNames(List<RoleItem> roles, List<String> ids) {
    if (ids.isEmpty) return 'Belum ada role';
    return ids.map((id) => roles.where((role) => role.id == id).firstOrNull?.name ?? id).join(', ');
  }

  Future<void> _setActive(MenuItem menu, bool active) async {
    setState(() {
      _busyId = menu.id;
      _notice = null;
    });
    try {
      await _repository.setMenuActive(menu.id!, active);
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal mengubah status menu "${menu.label}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() => _busyId = null);
    _menusChanged();
  }

  Future<void> _delete(MenuItem menu) async {
    final confirmed = await confirmAdminAction(
      context: context,
      title: 'Hapus Menu',
      message: 'Yakin ingin menghapus menu ${menu.label}? Semua pemetaan role untuk menu ini juga akan ikut terhapus.',
      confirmLabel: 'Hapus Menu',
    );
    if (!confirmed || !mounted) return;
    setState(() => _notice = null);
    try {
      await _repository.deleteMenu(menu.id!);
      _notice = ('Menu "${menu.label}" berhasil dihapus.', NoticeVariant.success);
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal menghapus menu "${menu.label}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() {});
    _menusChanged();
  }

  Future<void> _openForm(List<MenuItem> menus, List<RoleItem> roles, {MenuItem? menu}) async {
    // Setelah menu tersimpan tapi role gagal, form lanjut sebagai edit menu itu.
    String? savedId = menu?.id;
    var path = menu?.path ?? '/member';
    var icon = menuIconOptions.containsKey(menu?.icon) ? menu!.icon : 'menu';
    var section = menu?.section ?? MenuSection.utama;
    var badgeVariant = menu?.badgeVariant ?? '';
    var isActive = menu?.isActive ?? true;
    final roleIds = {...?menu?.roleIds};
    final paths = [if (!webMenuPaths.contains(path)) path, ...webMenuPaths];

    final saved = await showAdminFormSheet(
      context: context,
      title: menu == null ? 'Tambah Menu' : 'Edit Menu',
      texts: {
        'label': menu?.label ?? '',
        'code': menu?.code ?? '',
        'sort': '${menu?.sortOrder ?? (menus.length + 1) * 10}',
        'badge': menu?.badgeText ?? '',
      },
      fields: (context, setState, texts) {
        final editing = savedId != null;
        return [
          TextField(
            key: const Key('menu-label'),
            controller: texts['label'],
            maxLength: 50,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            decoration: const InputDecoration(labelText: 'Label Menu'),
          ),
          TextField(
            key: const Key('menu-code'),
            controller: texts['code'],
            enabled: !editing,
            maxLength: 50,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            decoration: InputDecoration(
              labelText: 'Kode Menu',
              hintText: 'contoh: booth_kamera',
              helperText: editing
                  ? 'Kode menu dikunci setelah dibuat karena menjadi identitas tetap menu.'
                  : 'Gunakan huruf kecil, angka, dan garis bawah (maksimal 50 karakter).',
              helperMaxLines: 2,
            ),
          ),
          formGap,
          DropdownButtonFormField<String>(
            key: const Key('menu-path'),
            isExpanded: true,
            initialValue: path,
            decoration: InputDecoration(
              labelText: 'Path Route',
              // Path yang belum dipetakan tetap boleh disimpan untuk web, tapi tidak tampil di HP.
              helperText: mobileRouteForWebPath(path) == null ? 'Path ini belum dikenal aplikasi mobile.' : null,
            ),
            items: [for (final value in paths) DropdownMenuItem(value: value, child: Text(value))],
            onChanged: (value) => setState(() => path = value ?? path),
          ),
          formGap,
          DropdownButtonFormField<String>(
            key: const Key('menu-icon'),
            isExpanded: true,
            initialValue: icon,
            decoration: const InputDecoration(labelText: 'Ikon'),
            items: [
              for (final entry in menuIconOptions.entries) DropdownMenuItem(value: entry.key, child: Text(entry.value)),
            ],
            onChanged: (value) => setState(() => icon = value ?? icon),
          ),
          formGap,
          DropdownButtonFormField<MenuSection>(
            key: const Key('menu-section'),
            isExpanded: true,
            initialValue: section,
            decoration: const InputDecoration(labelText: 'Section'),
            items: [
              for (final value in MenuSection.values)
                DropdownMenuItem(value: value, child: Text('${sectionLabel(value)} (${value.name})')),
            ],
            onChanged: (value) => setState(() => section = value ?? section),
          ),
          formGap,
          TextField(
            key: const Key('menu-sort'),
            controller: texts['sort'],
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            decoration: const InputDecoration(labelText: 'Urutan'),
          ),
          formGap,
          TextField(
            key: const Key('menu-badge'),
            controller: texts['badge'],
            maxLength: 20,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            decoration: const InputDecoration(labelText: 'Badge (Opsional)', hintText: 'Live / VIP'),
          ),
          DropdownButtonFormField<String>(
            key: const Key('menu-badge-variant'),
            isExpanded: true,
            initialValue: const ['', 'live', 'vip'].contains(badgeVariant) ? badgeVariant : '',
            decoration: const InputDecoration(labelText: 'Varian Badge'),
            items: const [
              DropdownMenuItem(value: '', child: Text('Bawaan')),
              DropdownMenuItem(value: 'live', child: Text('live')),
              DropdownMenuItem(value: 'vip', child: Text('vip')),
            ],
            onChanged: (value) => setState(() => badgeVariant = value ?? ''),
          ),
          CheckboxListTile(
            key: const Key('menu-is-active'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Menu Aktif (tampil di sidebar)'),
            value: isActive,
            onChanged: (value) => setState(() => isActive = value ?? isActive),
          ),
          const Text('Role yang Melihat Menu Ini', style: TextStyle(fontWeight: FontWeight.w700)),
          if (roles.isEmpty) const Text('Daftar role belum tersedia.'),
          for (final role in roles)
            CheckboxListTile(
              key: Key('menu-role-${role.id}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(role.name),
              value: roleIds.contains(role.id),
              onChanged: (checked) => setState(() => checked == true ? roleIds.add(role.id) : roleIds.remove(role.id)),
            ),
          const Text(
            'Mengubah pilihan role di sini hanya memengaruhi tampilan menu setelah dimuat ulang, '
            'bukan hak akses route atau API.',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
        ];
      },
      onSave: (texts) async {
        final label = texts['label']!.text.trim();
        final code = texts['code']!.text.trim();
        final sortOrder = int.tryParse(texts['sort']!.text.trim());
        if (label.isEmpty) return 'Label menu tidak boleh kosong.';
        if (label.length > 50) return 'Label menu maksimal 50 karakter.';
        if (savedId == null) {
          if (code.isEmpty) return 'Kode menu tidak boleh kosong.';
          if (!_menuCode.hasMatch(code)) return 'Kode menu hanya boleh berisi huruf kecil, angka, dan garis bawah.';
        }
        if (sortOrder == null) return 'Urutan menu harus berupa angka bulat.';

        final input = MenuInput(
          label: label,
          path: path,
          icon: icon,
          section: section,
          sortOrder: sortOrder,
          badgeText: texts['badge']!.text,
          badgeVariant: badgeVariant,
          isActive: isActive,
        );
        final MenuItem result;
        try {
          result = savedId == null ? await _repository.createMenu(code, input) : await _repository.updateMenu(savedId!, input);
        } catch (error) {
          return serverMessage(error, 'Gagal menyimpan data menu ke server.');
        }
        savedId = result.id ?? savedId;
        try {
          await _repository.setMenuRoles(savedId!, roleIds.toList());
          return null;
        } catch (error) {
          _menusChanged();
          return 'Data menu berhasil disimpan, tetapi pemetaan role gagal disimpan: '
              '${serverMessage(error, 'Terjadi kesalahan pada server.')} Periksa pilihan role lalu klik Simpan lagi.';
        }
      },
    );
    if (saved && mounted) {
      setState(() => _notice = null);
      _menusChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final menus = ref.watch(menusProvider);
    final roles = ref.watch(rolesProvider);
    final data = switch ((menus, roles)) {
      (AsyncData(value: final m), AsyncData(value: final r)) => AsyncData((m, r)),
      (AsyncError(:final error, :final stackTrace), _) || (_, AsyncError(:final error, :final stackTrace)) =>
        AsyncError<(List<MenuItem>, List<RoleItem>)>(error, stackTrace),
      _ => const AsyncLoading<(List<MenuItem>, List<RoleItem>)>(),
    };

    return AdminPage<(List<MenuItem>, List<RoleItem>)>(
      title: 'Manajemen Menu',
      description: 'Mengubah menu hanya mengubah yang tampil di navigasi; akses halaman dan API tetap diatur oleh role.',
      data: data,
      onRetry: () {
        ref.invalidate(menusProvider);
        ref.invalidate(rolesProvider);
      },
      onRefresh: () async {
        ref.invalidate(rolesProvider);
        ref.invalidate(menusProvider);
        await ref.read(menusProvider.future);
      },
      onAdd: () => _openForm(data.value!.$1, data.value!.$2),
      addLabel: 'Tambah Menu',
      onSearch: (value) => setState(() => _query = value.trim().toLowerCase()),
      searchHint: 'Cari label, kode, atau path',
      notice: _notice,
      emptyText: 'Belum ada data menu.',
      stats: (value) => [
        AdminStat('TOTAL MENU', 'Total menu yang terdaftar', value.$1.length),
        AdminStat('MENU AKTIF', 'Tampil di navigasi role terkait', value.$1.where((menu) => menu.isActive).length),
      ],
      items: (value) {
        final (list, roleList) = value;
        return [
          for (final menu in list)
            if (_query.isEmpty ||
                menu.label.toLowerCase().contains(_query) ||
                menu.code.toLowerCase().contains(_query) ||
                menu.path.toLowerCase().contains(_query))
              AdminRow(
                key: Key('menu-row-${menu.id}'),
                title: menu.label,
                trailingTitle: menu.badgeText == null || menu.badgeText!.isEmpty ? null : AdminTag(menu.badgeText!),
                lines: [
                  '${menu.code} · ${menu.path}',
                  '${sectionLabel(menu.section)} · urutan ${menu.sortOrder}',
                  _roleNames(roleList, menu.roleIds),
                ],
                active: menu.isActive,
                activeKey: Key('menu-active-${menu.id}'),
                onActiveChanged: _busyId == menu.id ? null : (active) => _setActive(menu, active),
                editKey: Key('menu-edit-${menu.id}'),
                onEdit: () => _openForm(list, roleList, menu: menu),
                deleteKey: Key('menu-delete-${menu.id}'),
                onDelete: () => _delete(menu),
              ),
        ];
      },
    );
  }
}
