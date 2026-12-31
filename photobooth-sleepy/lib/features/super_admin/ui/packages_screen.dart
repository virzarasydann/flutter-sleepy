import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/notice_banner.dart';
import '../../public/repositories/package_repository.dart';
import '../../public/models/package_item.dart';
import '../../public/ui/package_screen.dart';
import 'super_admin_providers.dart';
import 'widgets/admin_form_sheet.dart';
import 'widgets/admin_page.dart';

class PackagesScreen extends ConsumerStatefulWidget {
  const PackagesScreen({super.key});

  @override
  ConsumerState<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends ConsumerState<PackagesScreen> {
  String _query = '';
  (String, NoticeVariant)? _notice;
  String? _busyId;

  PackageRepository get _repository => ref.read(packageRepositoryProvider);

  Future<void> _setActive(PackageItem item, bool active) async {
    setState(() {
      _busyId = item.id;
      _notice = null;
    });
    try {
      await _repository.update(item.id!, item.copyWith(status: active ? PackageStatus.aktif : PackageStatus.nonAktif));
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal mengubah status paket "${item.name}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() => _busyId = null);
    ref.invalidate(packagesProvider);
  }

  Future<void> _delete(PackageItem item) async {
    final confirmed = await confirmAdminAction(
      context: context,
      title: 'Hapus paket?',
      message: 'Paket "${item.name}" akan dihapus dan tidak tampil lagi di halaman Paket Sewa.',
    );
    if (!confirmed || !mounted) return;
    setState(() => _notice = null);
    try {
      await _repository.delete(item.id!);
      _notice = ('Paket "${item.name}" berhasil dihapus.', NoticeVariant.success);
    } catch (error) {
      _notice = (serverMessage(error, 'Gagal menghapus paket "${item.name}".'), NoticeVariant.error);
    }
    if (!mounted) return;
    setState(() {});
    ref.invalidate(packagesProvider);
  }

  Future<void> _openForm({PackageItem? item}) async {
    var status = item?.status ?? PackageStatus.aktif;
    var populer = item?.populer ?? false;

    final saved = await showAdminFormSheet(
      context: context,
      title: item == null ? 'Tambah Paket' : 'Edit Paket',
      texts: {
        'name': item?.name ?? '',
        'description': item?.description ?? '',
        'price': item == null ? '' : '${item.harga}',
        'unit': item?.satuan ?? '',
        'note': item?.catatan ?? '',
      },
      fields: (context, setState, texts) => [
        TextField(
          key: const Key('package-name'),
          controller: texts['name'],
          maxLength: 50,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          decoration: const InputDecoration(labelText: 'Nama Paket'),
        ),
        TextField(
          key: const Key('package-description'),
          controller: texts['description'],
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Deskripsi'),
        ),
        formGap,
        TextField(
          key: const Key('package-price'),
          controller: texts['price'],
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Harga (Rp)', hintText: 'Contoh: 500000'),
        ),
        formGap,
        TextField(
          key: const Key('package-unit'),
          controller: texts['unit'],
          decoration: const InputDecoration(labelText: 'Satuan', hintText: 'Contoh: / bulan'),
        ),
        formGap,
        TextField(
          key: const Key('package-note'),
          controller: texts['note'],
          decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
        ),
        formGap,
        DropdownButtonFormField<PackageStatus>(
          key: const Key('package-status'),
          isExpanded: true,
          initialValue: status,
          decoration: const InputDecoration(labelText: 'Status Paket'),
          items: const [
            DropdownMenuItem(value: PackageStatus.aktif, child: Text('Aktif')),
            DropdownMenuItem(value: PackageStatus.nonAktif, child: Text('Non Aktif')),
          ],
          onChanged: (value) => setState(() => status = value ?? status),
        ),
        SwitchListTile(
          key: const Key('package-popular'),
          contentPadding: EdgeInsets.zero,
          title: const Text('Tandai sebagai Paling Populer'),
          value: populer,
          onChanged: (value) => setState(() => populer = value),
        ),
      ],
      onSave: (texts) async {
        final name = texts['name']!.text.trim();
        final description = texts['description']!.text.trim();
        final price = int.tryParse(texts['price']!.text.trim());
        if (name.isEmpty || description.isEmpty) return 'Nama dan deskripsi tidak boleh kosong.';
        if (price == null || price < 0) return 'Harga harus berupa angka bulat 0 atau lebih.';
        final input = PackageItem(
          name: name,
          description: description,
          status: status,
          populer: populer,
          harga: price,
          satuan: texts['unit']!.text.trim(),
          catatan: texts['note']!.text.trim(),
        );
        try {
          if (item == null) {
            await _repository.create(input);
          } else {
            await _repository.update(item.id!, input);
          }
          return null;
        } catch (error) {
          return serverMessage(error, 'Gagal menyimpan data paket ke server.');
        }
      },
    );
    if (saved && mounted) {
      setState(() => _notice = null);
      ref.invalidate(packagesProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final packages = ref.watch(packagesProvider);

    return AdminPage<List<PackageItem>>(
      title: 'Manajemen Paket',
      description: 'Kelola paket photobooth yang tampil di halaman Paket Sewa.',
      data: packages,
      onRetry: () => ref.invalidate(packagesProvider),
      onRefresh: () => ref.refresh(packagesProvider.future),
      onAdd: AppConfig.demoPaket ? null : _openForm,
      addLabel: 'Tambah Paket',
      onSearch: (value) => setState(() => _query = value.trim().toLowerCase()),
      searchHint: 'Cari nama paket',
      notice: AppConfig.demoPaket ? ('Data contoh untuk demo.', NoticeVariant.info) : _notice,
      emptyText: 'Tidak ada data paket.',
      stats: (list) => [
        AdminStat('TOTAL PAKET', 'Paket yang tersimpan', list.length),
        AdminStat('PAKET AKTIF', 'Tampil di halaman Paket Sewa', list.where((item) => item.status == PackageStatus.aktif).length),
      ],
      items: (list) => [
        for (final item in list)
          if (_query.isEmpty || item.name.toLowerCase().contains(_query))
            AdminRow(
              key: Key('package-row-${item.id}'),
              title: item.name,
              trailingTitle: item.populer ? const AdminTag('Paling Populer', color: AppColors.mint) : null,
              lines: [
                '${formatRupiah(item.harga)} ${item.satuan}'.trim(),
                item.description,
                item.status == PackageStatus.aktif ? 'Aktif' : 'Non Aktif',
              ],
              active: item.status == PackageStatus.aktif,
              activeKey: Key('package-active-${item.id}'),
              onActiveChanged: AppConfig.demoPaket || _busyId == item.id ? null : (active) => _setActive(item, active),
              editKey: Key('package-edit-${item.id}'),
              onEdit: AppConfig.demoPaket ? null : () => _openForm(item: item),
              deleteKey: Key('package-delete-${item.id}'),
              onDelete: AppConfig.demoPaket ? null : () => _delete(item),
            ),
      ],
    );
  }
}
