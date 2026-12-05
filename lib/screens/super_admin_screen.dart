import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/error/failure.dart';
import '../features/manajemen_user/domain/entities/user_profile_item.dart';
import '../features/manajemen_user/providers/manajemen_user_providers.dart';
import '../main.dart';
import '../theme/app_theme.dart';

class SuperAdminScreen extends ConsumerStatefulWidget {
  const SuperAdminScreen({super.key});

  @override
  ConsumerState<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends ConsumerState<SuperAdminScreen> {
  bool _maintenanceMode = false;
  bool _twoFactorAuth = true;

  final List<(String, String, String)> _integrations = [
    ('Firebase Auth & Firestore', 'Terhubung • Latensi 42ms', 'Aktif'),
    ('WhatsApp Gateway Majelis', 'Notifikasi pengingat kajian', 'Aktif'),
    ('Email SMTP & Buletin', 'Laporan bulanan otomatis', 'Siap'),
    ('Cloudinary Media Storage', 'Galeri & bukti transfer', 'Aktif'),
  ];

  final List<String> _auditLogs = [
    '30 Nov 2026, 13:10 • Bendahara mencatat infaq Rp 3.450.000',
    '30 Nov 2026, 11:45 • Ketua menyetujui jadwal Kajian Akbar',
    '29 Nov 2026, 19:20 • Pencadangan otomatis database selesai',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeRole = ref.watch(activeRoleProvider);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          'Super Admin Control Center',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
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
                          'Admin Utama',
                          style: GoogleFonts.inter(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.goldLuxury.withValues(alpha: 0.5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SYSTEM CONTROL CENTER',
                          style: GoogleFonts.inter(
                            color: AppColors.goldSoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: activeRole,
                          dropdownColor: AppColors.emeraldDark,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Simulasi Peran Aktif Aplikasi',
                            labelStyle: GoogleFonts.inter(color: AppColors.goldSoft),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                          items: const [
                            'Jamaah',
                            'Pengurus',
                            'Bendahara',
                            'Sekretaris',
                            'Ketua',
                            'Super Admin',
                          ]
                              .map(
                                (r) => DropdownMenuItem(value: r, child: Text(r)),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              ref.read(activeRoleProvider.notifier).state = val;
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Keamanan & Backup/Restore
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Keamanan & Backup / Restore',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Autentikasi Berlapis (2FA Pengurus)',
                              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              'Wajibkan verifikasi tambahan untuk akses kas & admin',
                              style: GoogleFonts.inter(fontSize: 12),
                            ),
                            activeThumbColor: AppColors.emeraldPrimary,
                            value: _twoFactorAuth,
                            onChanged: (v) => setState(() => _twoFactorAuth = v),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Mode Pemeliharaan Sistem',
                              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              'Batasi perubahan data saat migrasi atau pemulihan',
                              style: GoogleFonts.inter(fontSize: 12),
                            ),
                            activeThumbColor: AppColors.goldLuxury,
                            value: _maintenanceMode,
                            onChanged: (v) => setState(() => _maintenanceMode = v),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.emeraldPrimary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Backup data majelis berhasil dibuat.'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                                  label: Text('Backup Now', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColors.goldLuxury.withValues(alpha: 0.8),
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Opsi pemulihan titik cadangan tersedia.'),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.restore_rounded, size: 18),
                                  label: Text('Restore', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Manajemen User & Role
                  Text(
                    'User, Role & Permission',
                    style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  _buildUserStats(isDark),
                  const SizedBox(height: 12),
                  _buildUserList(),
                  const SizedBox(height: 18),

                  // Status Integrasi
                  Text(
                    'Integrasi Layanan',
                    style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ..._integrations.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.hub_rounded,
                            color: AppColors.goldLuxury,
                          ),
                          title: Text(
                            item.$1,
                            style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            item.$2,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: isDark ? Colors.white60 : AppColors.textSecondary,
                            ),
                          ),
                          trailing: Text(
                            item.$3,
                            style: GoogleFonts.inter(
                              color: AppColors.emeraldPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Audit Log
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Audit Log Terbaru',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ..._auditLogs.map(
                            (log) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                '• $log',
                                style: GoogleFonts.inter(fontSize: 13, height: 1.4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // MANAJEMEN USER & ROLE (data Appwrite)
  // ==========================================================================

  Widget _buildUserStats(bool isDark) {
    final stats = ref.watch(userStatsProvider);
    final items = [
      (Icons.groups_rounded, AppColors.emeraldPrimary, stats['total'] ?? 0, 'Total User'),
      (Icons.check_circle_rounded, AppColors.success, stats['aktif'] ?? 0, 'Aktif'),
      (Icons.hourglass_top_rounded, AppColors.warning, stats['pending'] ?? 0, 'Menunggu'),
      (Icons.block_rounded, AppColors.textSecondary, stats['nonaktif'] ?? 0, 'Nonaktif'),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : AppColors.textSecondary.withValues(alpha: 0.12),
                ),
              ),
              child: Column(
                children: [
                  Icon(items[i].$1, color: items[i].$2, size: 20),
                  const SizedBox(height: 6),
                  Text(
                    '${items[i].$3}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: items[i].$2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    items[i].$4,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      color: isDark ? Colors.white60 : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUserList() {
    final usersAsync = ref.watch(userListProvider);
    return usersAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.emeraldPrimary),
        ),
      ),
      error: (err, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Icon(Icons.error_outline_rounded, color: AppColors.danger, size: 32),
              const SizedBox(height: 8),
              Text(
                err is Failure ? err.message : 'Gagal memuat daftar user.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 13),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => ref.invalidate(userListProvider),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.emeraldPrimary.withValues(alpha: 0.6)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  'Coba Lagi',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
      data: (users) {
        if (users.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.person_off_rounded,
                    size: 36,
                    color: AppColors.textSecondary.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum ada user terdaftar.',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            for (final u in users)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    onTap: () => _showManageUserDialog(u),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.emeraldPrimary.withValues(alpha: 0.14),
                      child: const Icon(
                        Icons.person_rounded,
                        color: AppColors.emeraldPrimary,
                      ),
                    ),
                    title: Text(
                      u.name,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Peran: ${u.roleLabel}',
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor(u.status).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        u.statusLabel,
                        style: GoogleFonts.inter(
                          color: _statusColor(u.status),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'aktif':
        return AppColors.success;
      case 'nonaktif':
        return AppColors.textSecondary;
      default:
        return AppColors.warning;
    }
  }

  Future<void> _showManageUserDialog(UserProfileItem user) {
    return showDialog<void>(
      context: context,
      builder: (_) => _ManageUserDialog(user: user),
    );
  }
}

// ============================================================================
// DIALOG KELOLA USER — ubah peran & status (Super Admin)
// ============================================================================

class _ManageUserDialog extends ConsumerStatefulWidget {
  const _ManageUserDialog({required this.user});

  final UserProfileItem user;

  @override
  ConsumerState<_ManageUserDialog> createState() => _ManageUserDialogState();
}

class _ManageUserDialogState extends ConsumerState<_ManageUserDialog> {
  static const _roleChoices = [
    ('jamaah', 'Jamaah'),
    ('pengurus', 'Pengurus'),
    ('ketua', 'Ketua'),
    ('super_admin', 'Super Admin'),
  ];

  late String _selectedRole =
      _roleChoices.any((c) => c.$1 == widget.user.role)
          ? widget.user.role
          : 'jamaah';
  late String? _selectedSubRole = widget.user.subRole;
  bool _saving = false;

  bool get _isPengurusSelected => _selectedRole == 'pengurus';

  bool get _isSuperAdminTarget => widget.user.role == 'super_admin';

  Future<void> _saveRole() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(manajemenUserRepositoryProvider);
    try {
      await repo.setRole(
        userId: widget.user.userId,
        role: _selectedRole,
        subRole: _isPengurusSelected ? _selectedSubRole : null,
      );
      ref.invalidate(userListProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Peran ${widget.user.name} berhasil diperbarui.'),
        ),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyimpan peran: ${e.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal menyimpan peran: terjadi kesalahan tak terduga.'),
        ),
      );
    }
  }

  Future<void> _changeStatus(String newStatus, String successMessage) async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(manajemenUserRepositoryProvider);
    try {
      await repo.setStatus(userId: widget.user.userId, status: newStatus);
      ref.invalidate(userListProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(SnackBar(content: Text(successMessage)));
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: ${e.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content:
              Text('Gagal mengubah status: terjadi kesalahan tak terduga.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Kelola User',
        style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 17),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              user.name,
              style: GoogleFonts.inter(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Status saat ini: ${user.statusLabel}',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedRole,
              decoration: const InputDecoration(
                labelText: 'Ubah Peran',
                border: OutlineInputBorder(),
              ),
              items: _roleChoices
                  .map(
                    (c) => DropdownMenuItem(value: c.$1, child: Text(c.$2)),
                  )
                  .toList(),
              onChanged: _saving
                  ? null
                  : (val) {
                      if (val != null) {
                        setState(() => _selectedRole = val);
                      }
                    },
            ),
            if (_isPengurusSelected)
              DropdownButtonFormField<String?>(
                initialValue: _selectedSubRole,
                decoration: const InputDecoration(
                  labelText: 'Jabatan dalam Pengurus',
                  border: OutlineInputBorder(),
                ),
                items: UserProfileItem.pengurusSubRoles
                    .map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.$1,
                        child: Text(c.$2),
                      ),
                    )
                    .toList(),
                onChanged: _saving
                    ? null
                    : (val) => setState(() => _selectedSubRole = val),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
        if (!_isSuperAdminTarget)
          if (user.isPending)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
              ),
              onPressed: _saving ? null : () => _changeStatus('aktif', '${user.name} berhasil disetujui.'),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: const Text('Setujui'),
            )
          else if (user.isNonaktif)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
              ),
              onPressed: _saving ? null : () => _changeStatus('aktif', '${user.name} berhasil diaktifkan.'),
              icon: const Icon(Icons.play_arrow_rounded, size: 18),
              label: const Text('Aktifkan'),
            )
          else
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: _saving ? null : () => _changeStatus('nonaktif', '${user.name} berhasil dinonaktifkan.'),
              icon: const Icon(Icons.block_rounded, size: 18),
              label: const Text('Nonaktifkan'),
            ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.emeraldPrimary,
            foregroundColor: Colors.white,
          ),
          onPressed: _saving ? null : _saveRole,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan Peran'),
        ),
      ],
    );
  }
}
