import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../core/error/failure.dart';
import '../features/inventaris/domain/entities/inventory_entity.dart';
import '../features/inventaris/providers/inventaris_providers.dart';
import '../features/auth/providers/auth_providers.dart';
import '../theme/app_theme.dart';

class InventarisScreen extends ConsumerStatefulWidget {
  const InventarisScreen({super.key});

  @override
  ConsumerState<InventarisScreen> createState() => _InventarisScreenState();
}

class _InventarisScreenState extends ConsumerState<InventarisScreen> {
  String _selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? AppColors.danger : null,
      ),
    );
  }

  // --- CRUD ------------------------------------------------------------------

  Future<void> _openFormDialog([InventoryItem? existing]) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final quantityController =
        TextEditingController(text: existing != null ? '${existing.quantity}' : '');
    final locationController =
        TextEditingController(text: existing?.location ?? '');
    final descriptionController =
        TextEditingController(text: existing?.description ?? '');
    String selectedCondition =
        existing != null && InventoryItem.allConditions.contains(existing.condition)
            ? existing.condition
            : InventoryItem.conditionBaik;
    DateTime? acquisitionDate = existing?.acquisitionDate;
    final formKey = GlobalKey<FormState>();
    var hasError = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null ? 'Tambah Aset' : 'Edit Aset',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Nama aset *',
                      hintText: 'Contoh: Sound System Portable',
                    ),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                            ? 'Nama aset wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Jumlah *'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Jumlah wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCondition,
                    decoration: const InputDecoration(labelText: 'Kondisi *'),
                    items: InventoryItem.allConditions
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                  InventoryItem.labelOfCondition(c)),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedCondition = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: locationController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Lokasi',
                      hintText: 'Contoh: Aula Utama',
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Tanggal perolehan via showDatePicker.
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: acquisitionDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setDialogState(() => acquisitionDate = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Tanggal Perolehan',
                        suffixIcon: Icon(Icons.calendar_today_rounded, size: 20),
                      ),
                      child: Text(
                        acquisitionDate != null
                            ? DateFormat('d MMM y', 'id_ID')
                                .format(acquisitionDate!)
                            : 'Belum dipilih',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: acquisitionDate != null
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).hintColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descriptionController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi',
                      hintText: 'Keterangan singkat aset',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emeraldPrimary,
              ),
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;

                final messenger = ScaffoldMessenger.of(dialogContext);
                final navigator = Navigator.of(dialogContext);
                try {
                  final repo = ref.read(inventarisRepositoryProvider);
                  final quantity =
                      int.parse(quantityController.text.trim());
                  if (quantity < 0) {
                    throw const ValidationFailure(
                        'Jumlah tidak boleh kurang dari 0');
                  }
                  if (existing == null) {
                    await repo.createItem(
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      quantity: quantity,
                      condition: selectedCondition,
                      location: locationController.text.trim(),
                      acquisitionDate: acquisitionDate,
                      createdBy: ref.read(currentUidProvider),
                    );
                    messenger.showSnackBar(const SnackBar(
                      content: Text('Aset berhasil ditambahkan'),
                      behavior: SnackBarBehavior.floating,
                    ));
                  } else {
                    await repo.updateItem(
                      existing.id,
                      name: nameController.text.trim(),
                      description: descriptionController.text.trim(),
                      quantity: quantity,
                      condition: selectedCondition,
                      location: locationController.text.trim(),
                      acquisitionDate: acquisitionDate,
                    );
                    messenger.showSnackBar(const SnackBar(
                      content: Text('Aset berhasil diperbarui'),
                      behavior: SnackBarBehavior.floating,
                    ));
                  }
                  navigator.pop(true);
                } on Failure catch (e) {
                  messenger.showSnackBar(SnackBar(
                    content: Text(e.message),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.danger,
                  ));
                  hasError = true;
                } catch (_) {
                  messenger.showSnackBar(const SnackBar(
                    content: Text('Terjadi kesalahan tak terduga.'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.danger,
                  ));
                  hasError = true;
                }
              },
              child: Text(existing == null ? 'Simpan' : 'Perbarui'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && mounted) {
      if (hasError) return;
      ref.invalidate(inventarisListProvider);
    }
  }

  Future<void> _confirmDelete(InventoryItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Hapus Aset',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'Yakin ingin menghapus "${item.name}"? Tindakan ini tidak dapat dibatalkan.',
          style: GoogleFonts.inter(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    try {
      await ref.read(inventarisRepositoryProvider).deleteItem(item.id);
      ref.invalidate(inventarisListProvider);
      _showSnack('Aset "${item.name}" berhasil dihapus');
    } on Failure catch (e) {
      _showSnack(e.message, error: true);
    } catch (_) {
      _showSnack('Terjadi kesalahan tak terduga.', error: true);
    }
  }

  // --- Build -----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final kelola = bisaKelolaInventaris(user);
    final hapus = bisaHapusInventaris(user);
    final itemsAsync = ref.watch(inventarisListProvider);
    final categories = const ['Semua', 'Baik', 'Perlu Perbaikan', 'Rusak'];

    return Scaffold(
      body: Column(
        children: [
          // Seamless Emerald-Gold Gradient Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.emeraldDark,
                  AppColors.emeraldPrimary,
                  AppColors.greenSecondary,
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => smartBack(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Inventaris Aset Majelis',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                      ),
                      child: Text(
                        '${itemsAsync.valueOrNull?.length ?? 0} Aset',
                        style: GoogleFonts.inter(
                          color: AppColors.goldSoft,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (kelola)
                      IconButton(
                        tooltip: 'Tambah Aset',
                        onPressed: _openFormDialog,
                        icon: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 26),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() {}),
                  style: GoogleFonts.inter(fontSize: 14, color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Cari aset inventaris majelis...',
                    hintStyle: GoogleFonts.inter(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.goldLuxury),
                    filled: true,
                    fillColor: Colors.black.withValues(alpha: 0.2),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: AppColors.goldLuxury.withValues(alpha: 0.4)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.goldLuxury),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Category Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppColors.goldLuxury,
                          backgroundColor: Colors.black.withValues(alpha: 0.25),
                          labelStyle: GoogleFonts.inter(
                            color: isSelected ? Colors.black87 : Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isSelected ? AppColors.goldLuxury : Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          onSelected: (selected) {
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List of Inventaris
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
              ),
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off_rounded, size: 56, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text(
                        error is Failure ? error.message : 'Gagal memuat inventaris.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.emeraldPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        onPressed: () => ref.invalidate(inventarisListProvider),
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(
                          'Coba Lagi',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              data: (items) {
                final query = _searchController.text.toLowerCase();
                final filteredList = items.where((item) {
                  final matchesCategory = _selectedCategory == 'Semua' ||
                      item.conditionLabel == _selectedCategory;
                  final matchesSearch =
                      item.name.toLowerCase().contains(query) ||
                          item.location.toLowerCase().contains(query);
                  return matchesCategory && matchesSearch;
                }).toList();

                if (filteredList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined, size: 56, color: AppColors.textSecondary),
                        const SizedBox(height: 12),
                        Text(
                          _searchController.text.isEmpty
                              ? 'Belum ada aset inventaris'
                              : 'Tidak ada aset ditemukan',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 88),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final item = filteredList[index];
                    final chipColor = switch (item.condition) {
                      InventoryItem.conditionBaik => AppColors.success,
                      InventoryItem.conditionRusak => AppColors.danger,
                      _ => AppColors.warning,
                    };

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldPrimary.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.inventory_2_rounded,
                                  color: AppColors.emeraldPrimary,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            item.name,
                                            style: GoogleFonts.poppins(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: chipColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            item.conditionLabel,
                                            style: GoogleFonts.inter(
                                              color: chipColor,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            item.location.isEmpty
                                                ? 'Lokasi belum dicatat'
                                                : item.location,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        const Icon(Icons.numbers_rounded, size: 14, color: AppColors.goldLuxury),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${item.quantity}',
                                          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.goldLuxury),
                                        ),
                                      ],
                                    ),
                                    if (item.acquisitionDate != null) ...[
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.textSecondary),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Perolehan: ${DateFormat('d MMM y', 'id_ID').format(item.acquisitionDate!)}',
                                            style: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (kelola) ...[
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            onPressed: () => _openFormDialog(item),
                                            icon: const Icon(Icons.edit_rounded, size: 16),
                                            label: Text('Edit', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                                            style: TextButton.styleFrom(
                                              foregroundColor: AppColors.emeraldPrimary,
                                              padding: const EdgeInsets.symmetric(horizontal: 10),
                                            ),
                                          ),
                                          if (hapus) ...[
                                            const SizedBox(width: 8),
                                            TextButton.icon(
                                              onPressed: () => _confirmDelete(item),
                                              icon: const Icon(Icons.delete_outline_rounded, size: 16),
                                              label: Text('Hapus', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                                              style: TextButton.styleFrom(
                                                foregroundColor: AppColors.danger,
                                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
