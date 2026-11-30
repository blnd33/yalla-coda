import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:yalla_coda/game/board_geometry.dart';
import 'package:yalla_coda/game/ludo_game.dart';

void main() {
  test('track has 52 distinct cells and home columns do not overlap it', () {
    final track = BoardGeometry.track.toSet();
    expect(BoardGeometry.track.length, 52);
    expect(track.length, 52);
    for (var seat = 0; seat < 4; seat++) {
      for (var i = 0; i < 5; i++) {
        expect(track.contains(BoardGeometry.homeColumnCell(seat, i)), isFalse);
      }
    }
    // consecutive track cells are neighbours (including the wrap-around)
    for (var i = 0; i < 52; i++) {
      final (r1, c1) = BoardGeometry.track[i];
      final (r2, c2) = BoardGeometry.track[(i + 1) % 52];
      final d = (r1 - r2).abs() + (c1 - c2).abs();
      expect(
        d == 1 || ((r1 - r2).abs() == 1 && (c1 - c2).abs() == 1),
        isTrue,
        reason: 'step $i',
      );
    }
  });

  test('each seat enters its home column right before its start cell', () {
    final g = LudoGame(playerCount: 4, tokensPerPlayer: 1);
    for (var p = 0; p < 4; p++) {
      final last =
          BoardGeometry.track[g.absoluteCell(p, LudoGame.lastTrackStep)];
      final firstHome = BoardGeometry.homeColumnCell(g.seats[p], 0);
      final d = (last.$1 - firstHome.$1).abs() + (last.$2 - firstHome.$2).abs();
      expect(d, 1, reason: 'seat $p');
    }
  });

  test('needs a 6 to leave the yard and exact roll to finish', () {
    final g = LudoGame(playerCount: 2, tokensPerPlayer: 2);
    expect(g.movableTokens(0, 5), isEmpty);
    expect(g.movableTokens(0, 6), [0, 1]);
    g.progress[0][0] = 53;
    expect(g.canMove(0, 0, 3), isTrue);
    expect(g.canMove(0, 0, 4), isFalse);
  });

  test('capture sends the opponent home and grants an extra turn', () {
    final g = LudoGame(playerCount: 2, tokensPerPlayer: 1);
    // Player 1 (seat 2) token sitting on absolute cell 5 (not safe).
    g.progress[1][0] = (5 - 26 + 52) % 52;
    expect(g.absoluteCell(1, g.progress[1][0]), 5);
    g.progress[0][0] = 2;
    g.lastRoll = 3;
    final r = g.move(0, 0, 3);
    expect(r.captured.length, 1);
    expect(g.progress[1][0], LudoGame.inYard);
    expect(r.extraTurn, isTrue);
  });

  test('no capture on safe cells', () {
    final g = LudoGame(playerCount: 2, tokensPerPlayer: 1);
    g.progress[1][0] = (8 - 26 + 52) % 52; // star cell 8
    g.progress[0][0] = 5;
    final r = g.move(0, 0, 3);
    expect(r.captured, isEmpty);
    expect(g.progress[1][0], isNot(LudoGame.inYard));
  });

  test('finishing all tokens declares the winner', () {
    final g = LudoGame(playerCount: 3, tokensPerPlayer: 2);
    g.progress[0] = [LudoGame.finish, 54];
    final r = g.move(0, 1, 2);
    expect(r.reachedFinish, isTrue);
    expect(g.winner, 0);
    expect(r.extraTurn, isFalse);
  });

  test('random games always terminate with a winner', () {
    for (var seed = 0; seed < 200; seed++) {
      final players = 2 + seed % 3;
      final g = LudoGame(
        playerCount: players,
        tokensPerPlayer: 2 + seed % 3,
        random: Random(seed),
      );
      var turns = 0;
      while (!g.isOver && turns < 20000) {
        final roll = g.rollDice();
        final movable = g.movableTokens(g.current, roll);
        if (movable.isEmpty) {
          g.nextPlayer();
        } else {
          final res = g.move(g.current, g.chooseAiToken(g.current, roll), roll);
          if (!g.isOver) res.extraTurn ? g.keepTurn() : g.nextPlayer();
        }
        turns++;
      }
      expect(g.isOver, isTrue, reason: 'seed $seed');
    }
  });
}
