enum TujumanMode { daily, practice }

enum TujumanPlayStatus { inProgress, won, lost }

enum TujumanTileState { correct, present, absent }

class TujumanGuess {
  const TujumanGuess({
    required this.guess,
    required this.tiles,
  });

  final String guess;
  final List<TujumanTileState> tiles;

  factory TujumanGuess.fromJson(Map<String, dynamic> json) {
    final rawTiles = json['tiles'] as List?;
    return TujumanGuess(
      guess: '${json['guess'] ?? ''}',
      tiles: rawTiles == null
          ? const []
          : rawTiles
              .map((e) => _tileFromWire('$e'))
              .toList(growable: false),
    );
  }
}

TujumanTileState _tileFromWire(String raw) => switch (raw) {
      'correct' => TujumanTileState.correct,
      'present' => TujumanTileState.present,
      _ => TujumanTileState.absent,
    };

class TujumanPlay {
  const TujumanPlay({
    required this.status,
    required this.remaining,
    required this.guesses,
    this.solution,
  });

  final TujumanPlayStatus status;
  final int remaining;
  final List<TujumanGuess> guesses;
  final String? solution;

  bool get finished =>
      status == TujumanPlayStatus.won || status == TujumanPlayStatus.lost;

  factory TujumanPlay.fromJson(Map<String, dynamic> json) {
    final rawGuesses = json['guesses'] as List? ?? [];
    return TujumanPlay(
      status: _playStatusFromWire('${json['status'] ?? 'in_progress'}'),
      remaining: (json['remaining'] as num?)?.toInt() ?? 6,
      guesses: rawGuesses
          .whereType<Map>()
          .map((e) => TujumanGuess.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      solution: json['solution'] as String?,
    );
  }

  TujumanPlay copyWith({
    TujumanPlayStatus? status,
    int? remaining,
    List<TujumanGuess>? guesses,
    String? solution,
  }) {
    return TujumanPlay(
      status: status ?? this.status,
      remaining: remaining ?? this.remaining,
      guesses: guesses ?? this.guesses,
      solution: solution ?? this.solution,
    );
  }
}

TujumanPlayStatus _playStatusFromWire(String raw) => switch (raw) {
      'won' => TujumanPlayStatus.won,
      'lost' => TujumanPlayStatus.lost,
      _ => TujumanPlayStatus.inProgress,
    };

class TujumanExtraClue {
  const TujumanExtraClue({
    required this.kind,
    required this.text,
  });

  final String kind;
  final String text;

  factory TujumanExtraClue.fromJson(Map<String, dynamic> json) {
    return TujumanExtraClue(
      kind: '${json['kind'] ?? 'translation'}',
      text: '${json['text'] ?? ''}',
    );
  }
}

class TujumanPuzzle {
  const TujumanPuzzle({
    required this.mode,
    required this.puzzleId,
    required this.letterCount,
    required this.clue,
    required this.clueKind,
    required this.play,
    this.date,
    this.moreClues = const [],
    this.resumed = false,
  });

  final TujumanMode mode;
  /// Latihan: true bila server melanjutkan sesi in_progress (bukan puzzle baru).
  final bool resumed;
  final String puzzleId;
  final int letterCount;
  final String clue;
  final String clueKind;
  final TujumanPlay play;
  final String? date;
  final List<TujumanExtraClue> moreClues;

  factory TujumanPuzzle.fromJson(Map<String, dynamic> json) {
    final modeWire = '${json['mode'] ?? 'daily'}';
    final rawMore = json['more_clues'] as List? ?? [];
    return TujumanPuzzle(
      mode: modeWire == 'practice' ? TujumanMode.practice : TujumanMode.daily,
      resumed: json['resumed'] == true,
      puzzleId: '${json['puzzle_id'] ?? ''}',
      letterCount: (json['letter_count'] as num?)?.toInt() ?? 0,
      clue: '${json['clue'] ?? ''}',
      clueKind: '${json['clue_kind'] ?? 'translation'}',
      play: TujumanPlay.fromJson(
        Map<String, dynamic>.from(json['play'] as Map? ?? {}),
      ),
      date: json['date'] as String?,
      moreClues: rawMore
          .whereType<Map>()
          .map((e) => TujumanExtraClue.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }

  TujumanPuzzle copyWith({TujumanPlay? play}) {
    return TujumanPuzzle(
      mode: mode,
      puzzleId: puzzleId,
      letterCount: letterCount,
      clue: clue,
      clueKind: clueKind,
      play: play ?? this.play,
      date: date,
      moreClues: moreClues,
    );
  }
}

class TujumanGuessResult {
  const TujumanGuessResult({
    required this.status,
    this.reason,
    this.message,
    this.hint,
    this.tiles,
    required this.remaining,
    required this.playStatus,
    this.solution,
    this.notInDict = false,
  });

  final String status;
  final String? reason;
  final String? message;
  final String? hint;
  final List<TujumanTileState>? tiles;
  final int remaining;
  final TujumanPlayStatus playStatus;
  final String? solution;
  final bool notInDict;

  bool get isOk => status == 'ok';

  factory TujumanGuessResult.fromJson(Map<String, dynamic> json) {
    final rawTiles = json['tiles'] as List?;
    return TujumanGuessResult(
      status: '${json['status'] ?? ''}',
      reason: json['reason'] as String?,
      message: json['message'] as String?,
      hint: json['hint'] as String?,
      tiles: rawTiles
          ?.map((e) => _tileFromWire('$e'))
          .toList(growable: false),
      remaining: (json['remaining'] as num?)?.toInt() ?? 6,
      playStatus: _playStatusFromWire('${json['play_status'] ?? 'in_progress'}'),
      solution: json['solution'] as String?,
      notInDict: json['not_in_dict'] == true,
    );
  }
}

class TujumanApiException implements Exception {
  TujumanApiException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}