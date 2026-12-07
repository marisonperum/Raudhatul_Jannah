// ============================================================================
// DATA DEPENDENCY INSPECTOR — Super Admin Executive Tool for Orphan Audit
// ============================================================================
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/services/dependency_type.dart';
import '../core/services/orphan_protection_service.dart';
import '../core/services/user_protection_service.dart';
import '../features/auth/domain/entities/user_entity.dart';
import '../features/auth/providers/auth_providers.dart';
import '../features/donasi/providers/donasi_providers.dart';
import '../features/agenda/providers/agenda_providers.dart';
import '../features/polling/presentation/providers/poll_providers_v2.dart';
import '../features/manajemen_user/providers/manajemen_user_providers.dart';
import '../theme/app_theme.dart';

class DataDependencyInspectorScreen extends ConsumerStatefulWidget {
  const DataDependencyInspectorScreen({super.key});

  @override
  ConsumerState<DataDependencyInspectorScreen> createState() => _DataDependencyInspectorScreenState();
}

class _DataDependencyInspectorScreenState extends ConsumerState<DataDependencyInspectorScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isLoading = false;
  Map<String, Map<String, int>> _dependencyMap = {};
  Map<String, Map<String, int>> _userImpactMap = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _inspectAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _inspectAll() async {
    setState(() => _isLoading = true);
    final newDepMap = <String, Map<String, int>>{};
    final newUserMap = <String, Map<String, int>>{};

    try {
      // 1. Inspect Donation Programs
      final programs = ref.read(donationProgramsProvider).valueOrNull ?? const [];
      for (final p in programs) {
        final counts = await OrphanProtectionService.getDependencyCountsByType(
          type: DependencyType.donationProgram,
          parentId: p.id,
        );
        newDepMap['Program: ${p.title}'] = counts;
      }

      // 2. Inspect Events / Agenda
      final events = ref.read(agendaListProvider).valueOrNull ?? const [];
      for (final e in events) {
        final counts = await OrphanProtectionService.getDependencyCountsByType(
          type: DependencyType.event,
          parentId: e.id,
        );
        newDepMap['Agenda: ${e.title}'] = counts;
      }

      // 3. Inspect Polls
      final polls = ref.read(pollNotifierV2Provider).valueOrNull ?? const [];
      for (final poll in polls) {
        final counts = await OrphanProtectionService.getDependencyCountsByType(
          type: DependencyType.poll,
          parentId: poll.id,
        );
        newDepMap['Polling: ${poll.title}'] = counts;
      }

      // 4. Inspect User Impact Matrix
      final users = ref.read(userListProvider).valueOrNull ?? const [];
      for (final u in users) {
        final metrics = await UserProtectionService.getUserImpactMetrics(u.userId);
        newUserMap['User: ${u.name} (${u.role})'] = metrics;
      }
    } catch (e) {
      debugPrint('Error inspecting dependencies: $e');
    } finally {
      if (mounted) {
        setState(() {
          _dependencyMap = newDepMap;
          _userImpactMap = newUserMap;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null || user.role != UserRole.superAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(child: Text('Super Admin Access Only')),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B132B) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text('Data Dependency Inspector', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.emeraldDark,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.goldLuxury,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Entity Dependencies'),
            Tab(text: 'User Impact Matrix'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isLoading ? null : _inspectAll,
            tooltip: 'Refresh Inspection',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.emeraldPrimary))
          : TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Entity Dependencies
                RefreshIndicator(
                  onRefresh: _inspectAll,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildInfoBanner('Inspeksi relasi data induk (*parent*) dan data turunan (*child*) secara real-time untuk mencegah terbentuknya Orphan Data.'),
                      const SizedBox(height: 16),
                      Text('Daftar Entitas & Relasi Terhubung (${_dependencyMap.length})', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      if (_dependencyMap.isEmpty)
                        const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada entitas untuk diinspeksi.')))
                      else
                        ..._dependencyMap.entries.map((entry) {
                          final title = entry.key;
                          final counts = entry.value;
                          final hasChildren = counts.values.any((c) => c > 0);
                          return _buildInspectorCard(title, counts, hasChildren, isDark);
                        }),
                    ],
                  ),
                ),
                // Tab 2: User Impact Matrix
                RefreshIndicator(
                  onRefresh: _inspectAll,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildInfoBanner('Matriks pengaruh aktivitas pengguna (Donasi, Kas, Vote, Agenda, Notifikasi) saat akun disuspend atau disembunyikan.'),
                      const SizedBox(height: 16),
                      Text('Matriks Dampak Pengguna (${_userImpactMap.length} User)', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      if (_userImpactMap.isEmpty)
                        const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('Belum ada data user.')))
                      else
                        ..._userImpactMap.entries.map((entry) {
                          final title = entry.key;
                          final metrics = entry.value;
                          final totalActivity = metrics.values.fold(0, (sum, v) => sum + v);
                          return _buildInspectorCard(title, metrics, totalActivity > 0, isDark, isUser: true);
                        }),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildInfoBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.emeraldPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.emeraldPrimary.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_rounded, color: AppColors.emeraldPrimary, size: 24),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: GoogleFonts.plusJakartaSans(fontSize: 12, height: 1.4))),
        ],
      ),
    );
  }

  Widget _buildInspectorCard(String title, Map<String, int> data, bool hasActivity, bool isDark, {bool isUser = false}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.poppins(fontSize: 13.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  if (data.isEmpty)
                    Text('↳ Tidak ada aktivitas terhubung', style: GoogleFonts.plusJakartaSans(fontSize: 11.5, color: AppColors.textSecondary))
                  else
                    ...data.entries.map((c) => Text(
                          '↳ ${c.key}: ${c.value}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: c.value > 0 ? (isUser ? AppColors.emeraldPrimary : AppColors.danger) : AppColors.textSecondary,
                          ),
                        )),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: hasActivity ? (isUser ? Colors.blue.withValues(alpha: 0.15) : Colors.orange.withValues(alpha: 0.15)) : Colors.green.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                hasActivity ? (isUser ? '📊 Active User' : '🔒 Locked') : '✅ Clean',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: hasActivity ? (isUser ? Colors.blue.shade800 : Colors.orange.shade800) : Colors.green.shade800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
