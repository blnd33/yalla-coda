import 'dart:math';

/// Pure Ludo rules - no Flutter imports, so it is easy to test.
///
/// Each token has a *progress* value relative to its owner:
///   -1        in the yard (needs a 6 to come out)
///    0 .. 50  on the shared 52-cell track (0 = the owner's start cell)
///   51 .. 55  in the owner's private home column
///   56        finished
///
/// Rules (kept simple):
///  * Roll a 6 to bring a token out.
///  * Rolling a 6, capturing, or finishing a token gives another roll
///    (three 6s in a row ends the turn).
///  * Landing on an opponent on a non-safe cell sends it back to its yard.
///    Start cells and star cells are safe.
///  * You need the exact number to reach the finish.
///  * First player to finish all tokens wins.
class LudoGame {
  static const int trackLength = 52;
  static const int lastTrackStep = 50;
  static const int finish = 56;
  static const int inYard = -1;

  /// Track indices (seat 0 frame) that are safe: 4 start cells + 4 stars.
  static const Set<int> safeCells = {0, 8, 13, 21, 26, 34, 39, 47};

  final int playerCount;
  final int tokensPerPlayer;

  /// Board seat (0-3) of each player. Player 0 is always the human.
  final List<int> seats;

  /// progress[player][token]
  final List<List<int>> progress;

  final Random _rng;

  int current = 0;
  int? lastRoll;
  int sixesInARow = 0;
  int? winner;

  LudoGame({
    required this.playerCount,
    required this.tokensPerPlayer,
    Random? random,
  }) : assert(playerCount >= 2 && playerCount <= 4),
       assert(tokensPerPlayer >= 1 && tokensPerPlayer <= 4),
       seats = seatsFor(playerCount),
       progress = List.generate(
         playerCount,
         (_) => List.filled(tokensPerPlayer, inYard),
       ),
       _rng = random ?? Random();

  /// Board seats used for a given number of players.
  static List<int> seatsFor(int playerCount) => switch (playerCount) {
    2 => const [0, 2], // opposite corners
    3 => const [0, 1, 2],
    _ => const [0, 1, 2, 3],
  };

  bool get isOver => winner != null;

  /// Absolute track index (0-51) of a token that is on the shared track.
  int absoluteCell(int player, int prog) =>
      (seats[player] * 13 + prog) % trackLength;

  int rollDice() {
    final r = _rng.nextInt(6) + 1;
    lastRoll = r;
    sixesInARow = r == 6 ? sixesInARow + 1 : 0;
    return r;
  }

  bool canMove(int player, int token, int roll) {
    final p = progress[player][token];
    if (p == finish) return false;
    if (p == inYard) return roll == 6;
    return p + roll <= finish;
  }

  List<int> movableTokens(int player, int roll) => [
    for (var t = 0; t < tokensPerPlayer; t++)
      if (canMove(player, t, roll)) t,
  ];

  /// Moves a token and resolves captures / finish / win.
  /// Returns the step-by-step path (for animation) and what happened.
  MoveResult move(int player, int token, int roll) {
    assert(canMove(player, token, roll));
    final from = progress[player][token];
    final path = <int>[];
    if (from == inYard) {
      path.add(0);
    } else {
      for (var i = 1; i <= roll; i++) {
        path.add(from + i);
      }
    }
    final to = path.last;
    progress[player][token] = to;

    // Captures: only on the shared track and only on unsafe cells.
    final captured = <Capture>[];
    if (to <= lastTrackStep) {
      final cell = absoluteCell(player, to);
      if (!safeCells.contains(cell)) {
        for (var op = 0; op < playerCount; op++) {
          if (op == player) continue;
          for (var t = 0; t < tokensPerPlayer; t++) {
            final p = progress[op][t];
            if (p >= 0 && p <= lastTrackStep && absoluteCell(op, p) == cell) {
              captured.add(Capture(op, t, p));
              progress[op][t] = inYard;
            }
          }
        }
      }
    }

    final reachedFinish = to == finish;
    if (progress[player].every((p) => p == finish)) {
      winner = player;
    }

    final extraTurn =
        !isOver &&
        (roll == 6 || captured.isNotEmpty || reachedFinish) &&
        sixesInARow < 3;

    return MoveResult(
      player: player,
      token: token,
      path: path,
      captured: captured,
      reachedFinish: reachedFinish,
      extraTurn: extraTurn,
    );
  }

  /// Advance to the next player.
  void nextPlayer() {
    current = (current + 1) % playerCount;
    sixesInARow = 0;
    lastRoll = null;
  }

  /// Keep the turn (after a 6 / capture / finish).
  void keepTurn() {
    lastRoll = null;
  }

  /// Simple computer strategy:
  /// finish > capture > leave yard > escape danger onto a safe cell > furthest token.
  int chooseAiToken(int player, int roll) {
    final options = movableTokens(player, roll);
    if (options.length == 1) return options.first;

    int score(int t) {
      final from = progress[player][t];
      final to = from == inYard ? 0 : from + roll;
      if (to == finish) return 1000;
      if (to <= lastTrackStep) {
        final cell = absoluteCell(player, to);
        if (!safeCells.contains(cell) && _opponentAt(player, cell)) return 900;
      }
      if (from == inYard) return 800;
      if (to > lastTrackStep) return 600 + to; // safe in home column
      if (safeCells.contains(absoluteCell(player, to))) return 500 + to;
      return to; // otherwise push the most advanced token
    }

    options.sort((a, b) => score(b).compareTo(score(a)));
    return options.first;
  }

  bool _opponentAt(int player, int cell) {
    for (var op = 0; op < playerCount; op++) {
      if (op == player) continue;
      for (final p in progress[op]) {
        if (p >= 0 && p <= lastTrackStep && absoluteCell(op, p) == cell) {
          return true;
        }
      }
    }
    return false;
  }

  int finishedCount(int player) =>
      progress[player].where((p) => p == finish).length;
}

class Capture {
  final int player;
  final int token;
  final int fromProgress;
  const Capture(this.player, this.token, this.fromProgress);
}

class MoveResult {
  final int player;
  final int token;
  final List<int> path;
  final List<Capture> captured;
  final bool reachedFinish;
  final bool extraTurn;

  const MoveResult({
    required this.player,
    required this.token,
    required this.path,
    required this.captured,
    required this.reachedFinish,
    required this.extraTurn,
  });
}
