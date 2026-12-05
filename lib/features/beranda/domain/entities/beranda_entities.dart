// ============================================================================
// BERANDA ENTITIES — domain layer (read-only ringkasan untuk beranda)
// ============================================================================

class BerandaEvent {
  final String title;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String category;

  const BerandaEvent({
    required this.title,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.category,
  });
}

class BerandaAnnouncement {
  final String title;
  final DateTime publishDate;

  const BerandaAnnouncement({
    required this.title,
    required this.publishDate,
  });

  String get relativeTime {
    final diff = DateTime.now().difference(publishDate);
    if (diff.inMinutes < 60) return 'Baru saja';
    if (diff.inHours < 24) return '${diff.inHours} Jam lalu';
    if (diff.inDays < 7) return '${diff.inDays} Hari lalu';
    return '${diff.inDays ~/ 7} Minggu lalu';
  }

  /// Chip status: diumumkan dalam 24 jam terakhir = Baru.
  String get status => DateTime.now().difference(publishDate).inHours < 24 ? 'Baru' : 'Info';
}

class BerandaDonationProgram {
  final String title;
  final double targetAmount;
  final double collectedAmount;

  const BerandaDonationProgram({
    required this.title,
    required this.targetAmount,
    required this.collectedAmount,
  });

  double get progress =>
      targetAmount <= 0 ? 0 : (collectedAmount / targetAmount).clamp(0.0, 1.0);

  int get percent => (progress * 100).round();
}

class BerandaCashSummary {
  final double saldo;

  const BerandaCashSummary({required this.saldo});
}
