import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/error/failure.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/manajemen_user/domain/entities/user_profile_item.dart';
import '../features/manajemen_user/providers/manajemen_user_providers.dart';
import '../main.dart';
import '../theme/app_theme.dart';
import '../widgets/nav_helper.dart';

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
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () => context.push('/debug-notification'),
                            icon: const Icon(Icons.bug_report_rounded, size: 18),
                            label: Text('Notification Debug Center', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emeraldPrimary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: () => context.push('/dependency-inspector'),
                            icon: const Icon(Icons.shield_rounded, size: 18),
                            label: Text('Data Dependency Inspector', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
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

  bool get _isSelf {
    final currentUserId = ref.read(authStateProvider).valueOrNull?.uid;
    return currentUserId != null && currentUserId == widget.user.userId;
  }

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
      refreshAllUserProviders(ref);
      if (_isSelf) {
        await ref.read(authStateProvider.notifier).refreshProfile();
      }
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
      refreshAllUserProviders(ref);
      if (_isSelf) {
        await ref.read(authStateProvider.notifier).refreshProfile();
      }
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

  Future<void> _toggleSoftDelete() async {
    final messenger = ScaffoldMessenger.of(context);
    final newHidden = !widget.user.isHidden;

    setState(() => _saving = true);
    final repo = ref.read(manajemenUserRepositoryProvider);
    try {
      await repo.setHiddenStatus(userId: widget.user.userId, isHidden: newHidden);
      refreshAllUserProviders(ref);
      if (_isSelf) {
        await ref.read(authStateProvider.notifier).refreshProfile();
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            newHidden
                ? 'User ${widget.user.name} berhasil disembunyikan (Soft Delete).'
                : 'User ${widget.user.name} berhasil dipulihkan (Restore).',
          ),
          backgroundColor: newHidden ? AppColors.warning : AppColors.success,
        ),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengubah status soft delete: ${e.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal mengubah status soft delete: terjadi kesalahan.')),
      );
    }
  }

  Future<void> _approveAndSave() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(manajemenUserRepositoryProvider);
    final subRole = _isPengurusSelected ? _selectedSubRole : null;
    try {
      if (_selectedRole != widget.user.role || subRole != widget.user.subRole) {
        await repo.setRole(
          userId: widget.user.userId,
          role: _selectedRole,
          subRole: subRole,
        );
      }
      await repo.setStatus(userId: widget.user.userId, status: 'aktif');
      refreshAllUserProviders(ref);
      if (_isSelf) {
        await ref.read(authStateProvider.notifier).refreshProfile();
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Pendaftaran ${widget.user.name} berhasil disetujui!'),
          backgroundColor: AppColors.success,
        ),
      );
    } on Failure catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyetujui: ${e.message}')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Gagal menyetujui: terjadi kesalahan tak terduga.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = widget.user;
    final callerIsSuperAdmin =
        ref.watch(authStateProvider).valueOrNull?.role == UserRole.superAdmin;
    final canEditTarget = !_isSuperAdminTarget || callerIsSuperAdmin;

    final statusColor = user.isAktif
        ? AppColors.success
        : (user.isPending ? AppColors.warning : AppColors.textSecondary);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0xFFD4A652).withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: const Color(0xFFD4A652).withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. PREMIUM ISLAMIC EMERALD + GOLD HEADER WITH ORNAMENT
              Stack(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF022B26),
                          Color(0xFF0D5C4D),
                          Color(0xFF04423A),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        // Avatar dengan Gold Ring Glow
                        Container(
                          padding: const EdgeInsets.all(2.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFFD4A652), Color(0xFFF7E1AD)],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD4A652).withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFF022B26),
                            child: Text(
                              user.name.trim().isNotEmpty
                                  ? user.name.trim()[0].toUpperCase()
                                  : 'U',
                              style: GoogleFonts.poppins(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFFD4A652),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  // Role Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2.5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD4A652)
                                          .withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0xFFD4A652)
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: Text(
                                      user.roleLabel.toUpperCase(),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFFD4A652),
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                  // Status Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2.5),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.22),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: statusColor.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: statusColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          user.statusLabel.toUpperCase(),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                            color: statusColor,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white70, size: 20),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  // Background Islamic Ornament Vector Icon
                  Positioned(
                    right: -10,
                    top: -10,
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.08,
                        child: Icon(
                          Icons.brightness_3_rounded,
                          size: 96,
                          color: const Color(0xFFD4A652),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // 2. BODY CONTENT (DROPDOWNS WRAPPED IN PREMIUM CARD)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (user.isPending) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.hourglass_top_rounded,
                                color: AppColors.warning, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pendaftar baru menunggu verifikasi pengurus.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    if (canEditTarget) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF8F6F1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF334155)
                                : const Color(0xFFE2E8F0),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.tune_rounded,
                                    size: 16, color: Color(0xFF0D5C4D)),
                                const SizedBox(width: 8),
                                Text(
                                  'Pengaturan Peran Organisasi',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF0D5C4D),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedRole,
                              decoration: InputDecoration(
                                labelText: 'Pilih Peran User',
                                labelStyle: GoogleFonts.plusJakartaSans(
                                    fontSize: 12, fontWeight: FontWeight.w600),
                                filled: true,
                                fillColor: isDark
                                    ? const Color(0xFF0F172A)
                                    : Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                      color: isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFCBD5E1)),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                      color: isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFCBD5E1)),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(
                                      color: Color(0xFFD4A652), width: 1.5),
                                ),
                              ),
                              items: _roleChoices
                                  .map(
                                    (c) => DropdownMenuItem(
                                        value: c.$1, child: Text(c.$2)),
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
                            if (_isPengurusSelected) ...[
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String?>(
                                initialValue: _selectedSubRole,
                                decoration: InputDecoration(
                                  labelText: 'Jabatan Spesifik Pengurus',
                                  labelStyle: GoogleFonts.plusJakartaSans(
                                      fontSize: 12, fontWeight: FontWeight.w600),
                                  filled: true,
                                  fillColor: isDark
                                      ? const Color(0xFF0F172A)
                                      : Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                        color: isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFCBD5E1)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                        color: isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFCBD5E1)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFD4A652), width: 1.5),
                                  ),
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
                                    : (val) =>
                                        setState(() => _selectedSubRole = val),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],

                    // 3. ACTION BUTTONS (PERSIS PERSYARATAN POINT 8)
                    // Baris 1: Arsipkan / Soft Delete & Nonaktifkan / Aktifkan dalam satu baris
                    if (!_isSuperAdminTarget) ...[
                      Row(
                        children: [
                          // Tombol 1: Arsipkan / Soft Delete / Restore
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: user.isHidden
                                    ? AppColors.success
                                    : AppColors.warning,
                                side: BorderSide(
                                  color: user.isHidden
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: _saving ? null : _toggleSoftDelete,
                              icon: Icon(
                                user.isHidden
                                    ? Icons.restore_rounded
                                    : Icons.archive_outlined,
                                size: 16,
                              ),
                              label: Text(
                                user.isHidden ? 'Pulihkan' : 'Arsipkan',
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w700, fontSize: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Tombol 2: Nonaktifkan / Aktifkan / Setujui / Tolak
                          Expanded(
                            child: user.isPending
                                ? ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                    ),
                                    onPressed: _saving ? null : _approveAndSave,
                                    icon: const Icon(Icons.check_circle_rounded,
                                        size: 16),
                                    label: Text(
                                      'Setujui',
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12),
                                    ),
                                  )
                                : OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: user.isNonaktif
                                          ? AppColors.success
                                          : AppColors.danger,
                                      side: BorderSide(
                                        color: user.isNonaktif
                                            ? AppColors.success
                                            : AppColors.danger,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                    ),
                                    onPressed: _saving
                                        ? null
                                        : () => _changeStatus(
                                              user.isNonaktif
                                                  ? 'aktif'
                                                  : 'nonaktif',
                                              user.isNonaktif
                                                  ? '${user.name} berhasil diaktifkan.'
                                                  : '${user.name} berhasil dinonaktifkan.',
                                            ),
                                    icon: Icon(
                                      user.isNonaktif
                                          ? Icons.play_arrow_rounded
                                          : Icons.block_rounded,
                                      size: 16,
                                    ),
                                    label: Text(
                                      user.isNonaktif
                                          ? 'Aktifkan'
                                          : 'Nonaktifkan',
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Baris 2: Simpan Perubahan full width di bawah
                    if (canEditTarget)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D5C4D),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 4,
                            shadowColor:
                                const Color(0xFF0D5C4D).withValues(alpha: 0.4),
                          ),
                          onPressed: _saving ? null : _saveRole,
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.check_circle_outline_rounded,
                                        size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Simpan Perubahan',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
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
      ),
    );
  }
}
