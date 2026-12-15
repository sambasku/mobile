enum PetakateMode { daily, practice }

enum PetakatePlayStatus { inProgress, won, lost }

enum PetakateTileState { correct, present, absent }

class PetakateGuess {
  const PetakateGuess({
    required this.guess,
    required this.tiles,
  });

  final String guess;
  final List<PetakateTileState> tiles;

  factory PetakateGuess.fromJson(Map<String, dynamic> json) {
    final rawTiles = json['tiles'] as List?;
    return PetakateGuess(
      guess: '${json['guess'] ?? ''}',
      tiles: rawTiles == null
          ? const []
          : rawTiles
              .map((e) => _tileFromWire('$e'))
              .toList(growable: false),
    );
  }
}

PetakateTileState _tileFromWire(String raw) => switch (raw) {
      'correct' => PetakateTileState.correct,
      'present' => PetakateTileState.present,
      _ => PetakateTileState.absent,
    };

class PetakatePlay {
  const PetakatePlay({
    required this.status,
    required this.remaining,
    required this.guesses,
    this.solution,
  });

  final PetakatePlayStatus status;
  final int remaining;
  final List<PetakateGuess> guesses;
  final String? solution;

  bool get finished =>
      status == PetakatePlayStatus.won || status == PetakatePlayStatus.lost;

  factory PetakatePlay.fromJson(Map<String, dynamic> json) {
    final rawGuesses = json['guesses'] as List? ?? [];
    return PetakatePlay(
      status: _playStatusFromWire('${json['status'] ?? 'in_progress'}'),
      remaining: (json['remaining'] as num?)?.toInt() ?? 6,
      guesses: rawGuesses
          .whereType<Map>()
          .map((e) => PetakateGuess.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      solution: json['solution'] as String?,
    );
  }

  PetakatePlay copyWith({
    PetakatePlayStatus? status,
    int? remaining,
    List<PetakateGuess>? guesses,
    String? solution,
  }) {
    return PetakatePlay(
      status: status ?? this.status,
      remaining: remaining ?? this.remaining,
      guesses: guesses ?? this.guesses,
      solution: solution ?? this.solution,
    );
  }
}

PetakatePlayStatus _playStatusFromWire(String raw) => switch (raw) {
      'won' => PetakatePlayStatus.won,
      'lost' => PetakatePlayStatus.lost,
      _ => PetakatePlayStatus.inProgress,
    };

class PetakatePuzzle {
  const PetakatePuzzle({
    required this.mode,
    required this.puzzleId,
    required this.letterCount,
    required this.clue,
    required this.clueKind,
    required this.play,
    this.date,
  });

  final PetakateMode mode;
  final String puzzleId;
  final int letterCount;
  final String clue;
  final String clueKind;
  final PetakatePlay play;
  final String? date;

  factory PetakatePuzzle.fromJson(Map<String, dynamic> json) {
    final modeWire = '${json['mode'] ?? 'daily'}';
    return PetakatePuzzle(
      mode: modeWire == 'practice' ? PetakateMode.practice : PetakateMode.daily,
      puzzleId: '${json['puzzle_id'] ?? ''}',
      letterCount: (json['letter_count'] as num?)?.toInt() ?? 0,
      clue: '${json['clue'] ?? ''}',
      clueKind: '${json['clue_kind'] ?? 'translation'}',
      play: PetakatePlay.fromJson(
        Map<String, dynamic>.from(json['play'] as Map? ?? {}),
      ),
      date: json['date'] as String?,
    );
  }

  PetakatePuzzle copyWith({PetakatePlay? play}) {
    return PetakatePuzzle(
      mode: mode,
      puzzleId: puzzleId,
      letterCount: letterCount,
      clue: clue,
      clueKind: clueKind,
      play: play ?? this.play,
      date: date,
    );
  }
}

class PetakateGuessResult {
  const PetakateGuessResult({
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
  final List<PetakateTileState>? tiles;
  final int remaining;
  final PetakatePlayStatus playStatus;
  final String? solution;
  final bool notInDict;

  bool get isOk => status == 'ok';

  factory PetakateGuessResult.fromJson(Map<String, dynamic> json) {
    final rawTiles = json['tiles'] as List?;
    return PetakateGuessResult(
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

class PetakateApiException implements Exception {
  PetakateApiException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}