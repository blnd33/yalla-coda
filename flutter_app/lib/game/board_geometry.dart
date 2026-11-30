import 'dart:ui' show Offset;

import 'ludo_game.dart';

/// Maps game positions to points on a 15x15 board.
///
/// Everything is first described in a "base" frame where seat 0's yard is
/// top-left, then rotated 90 degrees counter-clockwise so the human (seat 0)
/// sits at the bottom-left like most Ludo apps. Points are in *cell units*:
/// (x, y) with the board spanning 0..15; a cell's centre is (c + .5, r + .5).
class BoardGeometry {
  static const int size = 15;

  /// The 52 shared track cells in the base frame as (row, col), clockwise,
  /// starting at seat 0's start cell.
  static const List<(int, int)> track = [
    (6, 1), (6, 2), (6, 3), (6, 4), (6, 5), //                 0-4
    (5, 6), (4, 6), (3, 6), (2, 6), (1, 6), (0, 6), //         5-10
    (0, 7), //                                                 11
    (0, 8), (1, 8), (2, 8), (3, 8), (4, 8), (5, 8), //         12-17
    (6, 9), (6, 10), (6, 11), (6, 12), (6, 13), (6, 14), //    18-23
    (7, 14), //                                                24
    (8, 14), (8, 13), (8, 12), (8, 11), (8, 10), (8, 9), //    25-30
    (9, 8), (10, 8), (11, 8), (12, 8), (13, 8), (14, 8), //    31-36
    (14, 7), //                                                37
    (14, 6), (13, 6), (12, 6), (11, 6), (10, 6), (9, 6), //    38-43
    (8, 5), (8, 4), (8, 3), (8, 2), (8, 1), (8, 0), //         44-49
    (7, 0), (6, 0), //                                         50-51
  ];

  /// Cell (row, col) of step i (0-4) of a seat's home column, base frame.
  static (int, int) homeColumnCell(int seat, int i) => switch (seat) {
    0 => (7, 1 + i),
    1 => (1 + i, 7),
    2 => (7, 13 - i),
    _ => (13 - i, 7),
  };

  /// Top-left (row, col) of each seat's 6x6 yard, base frame.
  static (int, int) yardOrigin(int seat) => switch (seat) {
    0 => (0, 0),
    1 => (0, 9),
    2 => (9, 9),
    _ => (9, 0),
  };

  /// Rotate a base-frame point (x, y) 90 degrees counter-clockwise.
  static Offset rotate(Offset p) => Offset(p.dy, size - p.dx);

  static Offset _cellCenter((int, int) rc) => Offset(rc.$2 + 0.5, rc.$1 + 0.5);

  /// Where a token should be drawn (cell units, rotated frame).
  static Offset tokenPoint(LudoGame game, int player, int token, int prog) {
    final seat = game.seats[player];
    Offset base;
    if (prog == LudoGame.inYard) {
      final (r0, c0) = yardOrigin(seat);
      final dx = token % 2 == 0 ? 2.0 : 4.0;
      final dy = token < 2 ? 2.0 : 4.0;
      base = Offset(c0 + dx, r0 + dy);
    } else if (prog <= LudoGame.lastTrackStep) {
      base = _cellCenter(track[game.absoluteCell(player, prog)]);
    } else if (prog < LudoGame.finish) {
      base = _cellCenter(
        homeColumnCell(seat, prog - LudoGame.lastTrackStep - 1),
      );
    } else {
      // Finished: inside the seat's triangle in the centre.
      base = switch (seat) {
        0 => const Offset(6.55, 7.5),
        1 => const Offset(7.5, 6.55),
        2 => const Offset(8.45, 7.5),
        _ => const Offset(7.5, 8.45),
      };
    }
    return rotate(base);
  }
}
