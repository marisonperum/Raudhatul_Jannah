// ============================================================================
// UNIT TEST — logika inti (helper, mapping, entitas)
// ============================================================================
import 'package:flutter_test/flutter_test.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/agenda/domain/entities/agenda_entity.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/auth/domain/entities/user_entity.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/beranda/providers/beranda_providers.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/donasi/domain/entities/donation_entities.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/kas/domain/entities/cash_entity.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/manajemen_user/domain/entities/user_profile_item.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/notifikasi/domain/entities/notification_entity.dart';
import 'package:majelis_taklim_raudhatul_jannah/features/hadits/domain/entities/hadits_entity.dart';
import 'package:majelis_taklim_raudhatul_jannah/main.dart';

void main() {
  group('formatRupiah', () {
    test('memformat angka dengan pemisah ribuan', () {
      expect(formatRupiah(0), contains('0'));
      final f = formatRupiah(48750000);
      expect(f, contains('48.750.000'));
      expect(f, startsWith('Rp'));
    });

    test('menangani nilai desimal tanpa error', () {
      expect(formatRupiah(1500.5), isA<String>());
    });
  });

  group('roleHome', () {
    UserEntity user(UserRole role, {bool bendahara = false}) => UserEntity(
          uid: 'u1',
          name: 'U',
          email: 'u@x.id',
          role: role,
          isBendahara: bendahara,
          isSekretaris: false,
          status: UserStatus.aktif,
        );

    test('semua role mendarat di /dashboard', () {
      expect(roleHome(user(UserRole.superAdmin)), '/dashboard');
      expect(roleHome(user(UserRole.ketua)), '/dashboard');
      expect(roleHome(user(UserRole.pengurus, bendahara: true)), '/dashboard');
      expect(roleHome(user(UserRole.pengurus)), '/dashboard');
      expect(roleHome(user(UserRole.jamaah)), '/dashboard');
    });

    test('adminHomeFor super admin ke /super-admin', () {
      expect(adminHomeFor(user(UserRole.superAdmin)), '/super-admin');
    });

    test('adminHomeFor ketua ke /ketua', () {
      expect(adminHomeFor(user(UserRole.ketua)), '/ketua');
    });

    test('adminHomeFor pengurus (bendahara sekalipun) ke /ketua', () {
      expect(adminHomeFor(user(UserRole.pengurus, bendahara: true)),
          '/ketua');
      expect(adminHomeFor(user(UserRole.pengurus)), '/ketua');
    });

    test('adminHomeFor jamaah tetap /dashboard', () {
      expect(adminHomeFor(user(UserRole.jamaah)), '/dashboard');
    });
  });

  group('canAccessRoute', () {
    UserEntity user(UserRole role) => UserEntity(
          uid: 'u1',
          name: 'U',
          email: 'u@x.id',
          role: role,
          isBendahara: false,
          isSekretaris: false,
          status: UserStatus.aktif,
        );

    test('jamaah tidak bisa membuka panel super admin', () {
      expect(canAccessRoute('/super-admin', user(UserRole.jamaah)), isFalse);
    });

    test('jamaah dialihkan dari panel ketua', () {
      expect(canAccessRoute('/ketua', user(UserRole.jamaah)), isFalse);
    });

    test('ketua boleh membuka panel ketua', () {
      expect(canAccessRoute('/ketua', user(UserRole.ketua)), isTrue);
    });

    test('super admin boleh membuka panel super admin', () {
      expect(canAccessRoute('/super-admin', user(UserRole.superAdmin)), isTrue);
    });

    test('pengurus dan jamaah boleh membuka kas-donasi', () {
      expect(canAccessRoute('/kas-donasi', user(UserRole.pengurus)), isTrue);
      expect(canAccessRoute('/kas-donasi', user(UserRole.jamaah)), isTrue);
    });

    test('rute umum terbuka untuk semua peran', () {
      for (final role in UserRole.values) {
        expect(canAccessRoute('/laporan', user(role)), isTrue);
        expect(canAccessRoute('/dashboard', user(role)), isTrue);
      }
    });
  });

  group('label helper', () {
    test('AgendaCategory.labelOf memetakan semua kategori', () {
      expect(AgendaCategory.labelOf('kajian'), 'Kajian');
      expect(AgendaCategory.labelOf('bakti_sosial'), isNotEmpty);
      expect(AgendaCategory.labelOf('tidak_ada'), 'Lainnya');
    });

    test('CashTransaction.labelOfType & labelOfStatus', () {
      expect(CashTransaction.labelOfType('pemasukan'), 'Pemasukan');
      expect(CashTransaction.labelOfStatus('verified'), 'Terverifikasi');
      expect(CashTransaction.labelOfStatus('pending'), 'Menunggu');
    });

    test('DonationProgram.progress dibatasi 0-1', () {
      final p = DonationProgram(
        id: 'p1',
        title: 'T',
        description: '',
        bannerUrl: '',
        targetAmount: 100,
        collectedAmount: 250,
        accountNumber: '',
        accountName: '',
        status: 'aktif',
        startDate: DateTime.utc(2026, 1, 1),
        endDate: null,
        createdBy: '',
      );
      expect(p.progress, 1.0);
      expect(p.progressPercent, 100);
    });
  });

  group('UserProfileItem', () {
    test('flagsFor memetakan sub-peran pengurus ke flag kompatibilitas', () {
      final (bBendahara, sBendahara) = UserProfileItem.flagsFor('bendahara');
      expect(bBendahara, isTrue);
      expect(sBendahara, isFalse);

      final (bSekretaris, sSekretaris) = UserProfileItem.flagsFor('sekretaris');
      expect(bSekretaris, isFalse);
      expect(sSekretaris, isTrue);

      final (bPembina, sPembina) =
          UserProfileItem.flagsFor('pembina_penasehat');
      expect(bPembina, isFalse);
      expect(sPembina, isFalse);

      final (bPelaksana, sPelaksana) =
          UserProfileItem.flagsFor('pelaksana_teknis');
      expect(bPelaksana, isFalse);
      expect(sPelaksana, isFalse);

      final (bNull, sNull) = UserProfileItem.flagsFor(null);
      expect(bNull, isFalse);
      expect(sNull, isFalse);
    });

    test('roleLabel menampilkan sub-peran pengurus', () {
      const bendahara = UserProfileItem(
        rowId: 'r1',
        userId: 'u1',
        name: 'N',
        role: 'pengurus',
        subRole: 'bendahara',
        isBendahara: true,
        isSekretaris: false,
        status: 'aktif',
      );
      expect(bendahara.roleLabel, 'Bendahara');
      expect(bendahara.statusLabel, 'Aktif');

      const pembina = UserProfileItem(
        rowId: 'r2',
        userId: 'u2',
        name: 'N',
        role: 'pengurus',
        subRole: 'pembina_penasehat',
        isBendahara: false,
        isSekretaris: false,
        status: 'aktif',
      );
      expect(pembina.roleLabel, 'Pembina & Penasehat');

      const pelaksana = UserProfileItem(
        rowId: 'r3',
        userId: 'u3',
        name: 'N',
        role: 'pengurus',
        subRole: 'pelaksana_teknis',
        isBendahara: false,
        isSekretaris: false,
        status: 'aktif',
      );
      expect(pelaksana.roleLabel, 'Pelaksana Teknis');

      const polos = UserProfileItem(
        rowId: 'r4',
        userId: 'u4',
        name: 'N',
        role: 'pengurus',
        isBendahara: false,
        isSekretaris: false,
        status: 'aktif',
      );
      expect(polos.roleLabel, 'Pengurus');
    });
  });

  group('Donation progress', () {
    test('target 0 tidak membagi dengan nol', () {
      final p = DonationProgram(
        id: 'p2',
        title: 'T',
        description: '',
        bannerUrl: '',
        targetAmount: 0,
        collectedAmount: 100,
        accountNumber: '',
        accountName: '',
        status: 'aktif',
        startDate: DateTime.utc(2026, 1, 1),
        endDate: null,
        createdBy: '',
      );
      expect(p.progress, 0);
    });
  });

  group('NotificationItem', () {
    test('menghitung jumlah notifikasi belum dibaca', () {
      final list = [
        NotificationItem(
          id: 'n1',
          title: 'Pengumuman Baru',
          message: 'Isi pengumuman',
          type: 'pengumuman',
          referenceId: 'ref1',
          isRead: false,
          createdAt: DateTime.now(),
        ),
        NotificationItem(
          id: 'n2',
          title: 'Agenda Baru',
          message: 'Isi agenda',
          type: 'kajian',
          referenceId: 'ref2',
          isRead: true,
          createdAt: DateTime.now(),
        ),
        NotificationItem(
          id: 'n3',
          title: 'Kas Baru',
          message: 'Isi kas',
          type: 'kas',
          referenceId: 'ref3',
          isRead: false,
          createdAt: DateTime.now(),
        ),
      ];
      final unreadCount = list.where((n) => !n.isRead).length;
      expect(unreadCount, 2);
    });
  });

  group('HaditsItem', () {
    test('membuat entitas HaditsItem dengan benar', () {
      final item = HaditsItem(
        id: 'h1',
        arabic: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ',
        translation: 'Niat amalan',
        narrator: 'HR. Bukhari No. 1',
        createdAt: DateTime.utc(2026, 1, 1),
      );
      expect(item.id, 'h1');
      expect(item.arabic, contains('الأَعْمَالُ'));
      expect(item.narrator, 'HR. Bukhari No. 1');
    });
  });
}
