// ============================================================================
// POLL ENTITY V2 — Musyawarah Jamaah Premium V2
// ============================================================================

enum PollStatus {
  scheduled, // 🟡 Akan Dimulai
  active, // 🟢 Sedang Berlangsung
  closed; // 🔴 Musyawarah Selesai

  String get label {
    switch (this) {
      case PollStatus.scheduled:
        return 'Akan Dimulai';
      case PollStatus.active:
        return 'Sedang Berlangsung';
      case PollStatus.closed:
        return 'Musyawarah Selesai';
    }
  }

  String get emojiLabel {
    switch (this) {
      case PollStatus.scheduled:
        return '🟡 Akan Dimulai';
      case PollStatus.active:
        return '🟢 Sedang Berlangsung';
      case PollStatus.closed:
        return '🔴 Musyawarah Selesai';
    }
  }
}

class PollOptionV2 {
  final String id;
  final String pollId;
  final String optionText;
  final int sortOrder;
  final int voteCount;

  const PollOptionV2({
    required this.id,
    required this.pollId,
    required this.optionText,
    required this.sortOrder,
    required this.voteCount,
  });

  PollOptionV2 copyWith({
    String? id,
    String? pollId,
    String? optionText,
    int? sortOrder,
    int? voteCount,
  }) {
    return PollOptionV2(
      id: id ?? this.id,
      pollId: pollId ?? this.pollId,
      optionText: optionText ?? this.optionText,
      sortOrder: sortOrder ?? this.sortOrder,
      voteCount: voteCount ?? this.voteCount,
    );
  }
}

class PollVoteV2 {
  final String id;
  final String pollId;
  final String optionId;
  final String userId;
  final String userName;
  final String userRole;
  final DateTime votedAt;

  const PollVoteV2({
    required this.id,
    required this.pollId,
    required this.optionId,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.votedAt,
  });
}

class PollEntityV2 {
  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final bool isAnonymous;
  final bool allowMultipleChoice;
  final int totalVotes;
  final String createdBy;
  final String createdByName;
  final String creatorRole;
  final List<PollOptionV2> options;
  final List<String>
      userVotedOptionIds; // Opsi yang sudah dipilih oleh current user
  final DateTime createdAt;
  final DateTime updatedAt;

  // Participation stats
  final int totalActiveJamaah; // Total jamaah aktif di majelis

  const PollEntityV2({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.isAnonymous,
    required this.allowMultipleChoice,
    required this.totalVotes,
    required this.createdBy,
    required this.createdByName,
    required this.creatorRole,
    required this.options,
    required this.userVotedOptionIds,
    required this.createdAt,
    required this.updatedAt,
    this.totalActiveJamaah = 350, // default estimation
  });

  // Automatic Status Engine
  PollStatus get status {
    final now = DateTime.now();
    if (now.isBefore(startDate)) {
      return PollStatus.scheduled;
    } else if (now.isAfter(endDate)) {
      return PollStatus.closed;
    } else {
      return PollStatus.active;
    }
  }

  bool get hasVoted => userVotedOptionIds.isNotEmpty;

  String get displayTitle =>
      title.trim().length < 3 ? 'Musyawarah Jamaah' : title.trim();

  String get displayDescription => description.trim().length < 8
      ? 'Silakan sampaikan pilihan dan pandangan Anda dalam musyawarah ini.'
      : description.trim();

  // Countdown Realtime Calculator
  String get countdownText {
    final now = DateTime.now();
    if (now.isBefore(startDate)) {
      final diff = startDate.difference(now);
      if (diff.inDays > 0) {
        return '⏳ Dimulai dalam ${diff.inDays} Hari';
      } else if (diff.inHours > 0) {
        return '⏳ Dimulai dalam ${diff.inHours} Jam';
      } else {
        return '⏳ Segera Dimulai';
      }
    } else if (now.isAfter(endDate)) {
      return '🔴 Musyawarah Selesai';
    } else {
      final diff = endDate.difference(now);
      if (diff.inDays > 0) {
        return '⏳ Berakhir dalam ${diff.inDays} Hari';
      } else if (diff.inHours > 0) {
        return '⏳ Berakhir dalam ${diff.inHours} Jam';
      } else if (diff.inMinutes > 0) {
        return '⏳ Berakhir dalam ${diff.inMinutes} Menit';
      } else {
        return '⏳ Segera Berakhir';
      }
    }
  }

  // Participation calculations
  int get votedJamaahCount => totalVotes; // Approximate or unique voters
  int get notVotedJamaahCount =>
      (totalActiveJamaah - votedJamaahCount).clamp(0, totalActiveJamaah);
  double get participationPercentage {
    if (totalActiveJamaah <= 0) return 0.0;
    return ((votedJamaahCount / totalActiveJamaah) * 100).clamp(0.0, 100.0);
  }

  PollEntityV2 copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    bool? isAnonymous,
    bool? allowMultipleChoice,
    int? totalVotes,
    String? createdBy,
    String? createdByName,
    String? creatorRole,
    List<PollOptionV2>? options,
    List<String>? userVotedOptionIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? totalActiveJamaah,
  }) {
    return PollEntityV2(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isAnonymous: isAnonymous ?? this.isAnonymous,
      allowMultipleChoice: allowMultipleChoice ?? this.allowMultipleChoice,
      totalVotes: totalVotes ?? this.totalVotes,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      creatorRole: creatorRole ?? this.creatorRole,
      options: options ?? this.options,
      userVotedOptionIds: userVotedOptionIds ?? this.userVotedOptionIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      totalActiveJamaah: totalActiveJamaah ?? this.totalActiveJamaah,
    );
  }
}
