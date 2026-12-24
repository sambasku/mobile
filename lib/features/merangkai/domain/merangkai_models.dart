enum MerangkaiPlayMode { free, challenge, challengeDaily }

String merangkaiModeWire(MerangkaiPlayMode mode) => switch (mode) {
      MerangkaiPlayMode.challenge => 'challenge',
      MerangkaiPlayMode.challengeDaily => 'challenge_daily',
      MerangkaiPlayMode.free => 'free',
    };

MerangkaiPlayMode merangkaiModeFromWire(String raw) => switch (raw) {
      'challenge' => MerangkaiPlayMode.challenge,
      'challenge_daily' => MerangkaiPlayMode.challengeDaily,
      _ => MerangkaiPlayMode.free,
    };

bool merangkaiIsTimedChallenge(MerangkaiPlayMode mode) =>
    mode == MerangkaiPlayMode.challenge ||
    mode == MerangkaiPlayMode.challengeDaily;

String merangkaiAnalyticsMode(MerangkaiPlayMode mode) => switch (mode) {
      MerangkaiPlayMode.free => 'bebas',
      MerangkaiPlayMode.challenge => 'tantangan',
      MerangkaiPlayMode.challengeDaily => 'tantangan_harian',
    };

class MerangkaiFoundWord {
  const MerangkaiFoundWord({
    required this.normalized,
    required this.wordId,
    required this.lemma,
  });

  final String normalized;
  final String wordId;
  final String lemma;

  factory MerangkaiFoundWord.fromJson(Map<String, dynamic> json) {
    return MerangkaiFoundWord(
      normalized: json['normalized'] as String? ?? '',
      wordId: json['word_id'] as String? ?? '',
      lemma: json['lemma'] as String? ?? '',
    );
  }
}

class MerangkaiSession {
  const MerangkaiSession({
    required this.sessionId,
    required this.mode,
    required this.grid,
    required this.foundCount,
    required this.status,
    this.target,
    this.endsAt,
    this.secondsRemaining,
    this.found = const [],
    this.dailyDate,
  });

  final String sessionId;
  final MerangkaiPlayMode mode;
  final String? dailyDate;
  final List<String> grid;
  final int foundCount;
  final String status;
  final int? target;
  final DateTime? endsAt;
  final int? secondsRemaining;
  final List<MerangkaiFoundWord> found;

  bool get isFinished => status == 'won' || status == 'lost';

  MerangkaiSession copyWith({
    List<String>? grid,
    int? foundCount,
    String? status,
    DateTime? endsAt,
    int? secondsRemaining,
    List<MerangkaiFoundWord>? found,
  }) {
    return MerangkaiSession(
      sessionId: sessionId,
      mode: mode,
      grid: grid ?? this.grid,
      foundCount: foundCount ?? this.foundCount,
      status: status ?? this.status,
      target: target,
      endsAt: endsAt ?? this.endsAt,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      found: found ?? this.found,
      dailyDate: dailyDate,
    );
  }

  factory MerangkaiSession.fromJson(Map<String, dynamic> json) {
    final foundRaw = json['found'];
    return MerangkaiSession(
      sessionId: json['session_id'] as String,
      mode: merangkaiModeFromWire(json['mode'] as String? ?? 'free'),
      grid: (json['grid'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      foundCount: json['found_count'] as int? ?? 0,
      status: json['status'] as String? ?? 'in_progress',
      target: json['target'] as int?,
      endsAt: json['ends_at'] != null
          ? DateTime.tryParse(json['ends_at'] as String)
          : null,
      secondsRemaining: json['seconds_remaining'] as int?,
      dailyDate: json['daily_date'] as String?,
      found: foundRaw is List
          ? foundRaw
              .map((e) => MerangkaiFoundWord.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }
}

class MerangkaiSubmitResult {
  const MerangkaiSubmitResult.ok({
    required this.wordLength,
    required this.foundCount,
    required this.replacements,
    required this.status,
    this.target,
    this.secondsRemaining,
    this.comboBonusSeconds,
  }) : ok = true,
       code = null,
       hint = null;

  const MerangkaiSubmitResult.fail({required this.code, this.hint})
    : ok = false,
      wordLength = null,
      foundCount = null,
      replacements = null,
      status = null,
      target = null,
      secondsRemaining = null,
      comboBonusSeconds = null;

  final bool ok;
  final String? code;
  final String? hint;
  final int? wordLength;
  final int? foundCount;
  final List<MerangkaiReplacement>? replacements;
  final String? status;
  final int? target;
  final int? secondsRemaining;
  final int? comboBonusSeconds;

  factory MerangkaiSubmitResult.fromJson(Map<String, dynamic> json) {
    if (json['ok'] != true) {
      return MerangkaiSubmitResult.fail(
        code: json['code'] as String? ?? 'UNKNOWN',
        hint: json['hint'] as String?,
      );
    }
    final replacements = (json['replacements'] as List<dynamic>? ?? [])
        .map(
          (e) => MerangkaiReplacement.fromJson(e as Map<String, dynamic>),
        )
        .toList();
    return MerangkaiSubmitResult.ok(
      wordLength: json['word_length'] as int? ?? 0,
      foundCount: json['found_count'] as int? ?? 0,
      replacements: replacements,
      status: json['status'] as String? ?? 'in_progress',
      target: json['target'] as int?,
      secondsRemaining: json['seconds_remaining'] as int?,
      comboBonusSeconds: json['combo_bonus_seconds'] as int?,
    );
  }
}

class MerangkaiReplacement {
  const MerangkaiReplacement({
    required this.r,
    required this.c,
    required this.letter,
  });

  final int r;
  final int c;
  final String letter;

  factory MerangkaiReplacement.fromJson(Map<String, dynamic> json) {
    return MerangkaiReplacement(
      r: json['r'] as int,
      c: json['c'] as int,
      letter: json['letter'] as String,
    );
  }
}

class MerangkaiDailyLeaderboardEntry {
  const MerangkaiDailyLeaderboardEntry({
    required this.rank,
    required this.foundCount,
    required this.secondsRemaining,
    required this.status,
    this.username,
    this.displayName,
  });

  final int rank;
  final String? username;
  final String? displayName;
  final int foundCount;
  final int secondsRemaining;
  final String status;

  factory MerangkaiDailyLeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return MerangkaiDailyLeaderboardEntry(
      rank: json['rank'] as int? ?? 0,
      username: json['username'] as String?,
      displayName: json['display_name'] as String?,
      foundCount: json['found_count'] as int? ?? 0,
      secondsRemaining: json['seconds_remaining'] as int? ?? 0,
      status: json['status'] as String? ?? '',
    );
  }
}

class MerangkaiDailyLeaderboard {
  const MerangkaiDailyLeaderboard({
    required this.dailyDate,
    required this.entries,
  });

  final String dailyDate;
  final List<MerangkaiDailyLeaderboardEntry> entries;

  factory MerangkaiDailyLeaderboard.fromJson(Map<String, dynamic> json) {
    final raw = json['entries'] as List<dynamic>? ?? [];
    return MerangkaiDailyLeaderboard(
      dailyDate: json['daily_date'] as String? ?? '',
      entries: raw
          .map(
            (e) => MerangkaiDailyLeaderboardEntry.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}