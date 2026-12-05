import 'package:flutter/material.dart';
import '../widgets/nav_helper.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';

class PengurusScreen extends StatelessWidget {
  const PengurusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Management Panel Pengurus'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => smartBack(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.people_alt_rounded, color: AppColors.emeraldPrimary),
                title: const Text('Kelola Data Jamaah', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Verifikasi & update status keanggotaan'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/jamaah'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_note_rounded, color: AppColors.emeraldPrimary),
                title: const Text('Kelola Jadwal & Agenda', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Atur pengajian rutin & penceramah'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/kegiatan'),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                leading: const Icon(Icons.inventory_2_rounded, color: AppColors.emeraldPrimary),
                title: const Text('Inventaris Aset Majelis', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Karpet, sound system, & perlengkapan'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push('/inventaris'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
