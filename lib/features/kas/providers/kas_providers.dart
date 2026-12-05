// ============================================================================
// PROVIDERS — kas (cash transactions)
// ============================================================================
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/entities/user_entity.dart';
import '../../agenda/providers/agenda_providers.dart'
    show canManageContent;
import '../data/repositories/cash_repository_impl.dart';
import '../domain/entities/cash_entity.dart';
import '../domain/repositories/cash_repository.dart';

final cashRepositoryProvider = Provider<CashRepository>((ref) {
  return CashRepositoryImpl();
});

/// Filter status verifikasi aktif: 'Semua' | 'pending' | 'verified'.
final cashStatusFilterProvider = StateProvider<String>((ref) => 'Semua');

/// Filter tahun laporan (null = tahun berjalan).
final cashYearFilterProvider = StateProvider<int?>((ref) => null);

final cashListProvider = FutureProvider.autoDispose<List<CashTransaction>>((ref) {
  final status = ref.watch(cashStatusFilterProvider);
  final year = ref.watch(cashYearFilterProvider);
  return ref.watch(cashRepositoryProvider).getTransactions(
        verificationStatus: status,
        year: year,
      );
});

/// Ringkasan kas dari transaksi TERVERIFIKASI: saldo, pemasukan, pengeluaran.
final cashSummaryProvider = FutureProvider.autoDispose<CashSummary>((ref) async {
  final all = await ref.watch(cashRepositoryProvider).getTransactions(
        verificationStatus: 'verified',
      );
  double income = 0;
  double expense = 0;
  for (final t in all) {
    if (t.isIncome) {
      income += t.amount;
    } else {
      expense += t.amount;
    }
  }
  return CashSummary(income: income, expense: expense, balance: income - expense);
});

class CashSummary {
  final double income;
  final double expense;
  final double balance;

  const CashSummary({
    required this.income,
    required this.expense,
    required this.balance,
  });
}

/// Jumlah transaksi menunggu verifikasi (badge untuk Ketua).
final pendingCashCountProvider = Provider<int>((ref) {
  final list = ref.watch(cashListProvider).valueOrNull ?? const [];
  return list.where((t) => t.isPending).length;
});

/// Kelola kas: Pengurus (termasuk Bendahara), Ketua, Super Admin.
bool canManageCash(UserEntity? user) {
  return canManageContent(user) || (user != null && user.isBendahara);
}

/// Verifikasi kas: Pengurus / Ketua / Super Admin.
bool canVerifyCash(UserEntity? user) {
  return canManageContent(user);
}

/// Team Appwrite yang diikuti pembuat — dipakai untuk permission row baru.
/// (Appwrite melarang user memberi permission team yang tidak dia ikuti.)
List<String> creatorTeamsFor(UserEntity? user) {
  if (user == null) return const [];
  switch (user.role) {
    case UserRole.superAdmin:
      return const ['pengurus', 'ketua', 'super_admin'];
    case UserRole.ketua:
      return const ['ketua'];
    case UserRole.pengurus:
      return const ['pengurus'];
    case UserRole.jamaah:
      return const [];
  }
}
