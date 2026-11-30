import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../config.dart';
import '../game/board_geometry.dart';
import '../game/ludo_game.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/dice.dart';
import '../widgets/effects.dart';
import '../widgets/game_background.dart';
import '../widgets/ludo_board.dart';
import '../widgets/toy_button.dart';

enum _Phase { setup, playing, finished }

/// Single-device Ludo: you (player 0) against 1-3 computer crew members.
/// Pops with the updated [UserProfile] when the result has been saved.
class LudoScreen extends StatefulWidget {
  final UserProfile profile;
  const LudoScreen({super.key, required this.profile});

  @override
  State<LudoScreen> createState() => _LudoScreenState();
}

class _LudoScreenState extends State<LudoScreen> {
  late UserProfile _me = widget.profile;
  _Phase _phase = _Phase.setup;

  // Setup choices
  int _players = 2;
  int _tokens = 4;
  late int _stake = _defaultStake();

  // Match state
  LudoGame? _game;
  List<CrewMember> _members = const [];
  int? _dice;
  int? _pendingRoll;
  bool _rolling = false;
  bool _awaitingRoll = false;
  Set<int> _pickable = {};
  final Map<(int, int), int> _override = {};
  final List<BoardBurst> _bursts = [];
  int _burstId = 0;
  String _message = '';
  bool _alive = true;

  // Result
  GameResult? _result;
  String? _resultError;
  bool _saving = false;

  final _rng = Random();

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }

  int _defaultStake() {
    final affordable = AppConfig.stakeOptions
        .where((s) => s <= _me.coins)
        .toList();
    return affordable.isEmpty ? 0 : affordable.first;
  }

  List<CrewMember> _lineup(int players) => [
    Crew.byKey(_me.avatar),
    ...Crew.opponentsFor(_me.avatar, players - 1),
  ];

  Future<void> _wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  void _set(VoidCallback fn) {
    if (_alive && mounted) setState(fn);
  }

  String _name(int player) => player == 0 ? 'You' : _members[player].name;

  Color _seatColor(int player) => YC.seatColors[_game!.seats[player]];

  // ------------------------------------------------------------------ flow

  void _start() {
    if (_stake <= 0 || _stake > _me.coins) return;
    _set(() {
      _game = LudoGame(playerCount: _players, tokensPerPlayer: _tokens);
      _members = _lineup(_players);
      _phase = _Phase.playing;
      _dice = null;
      _result = null;
      _resultError = null;
      _override.clear();
      _bursts.clear();
    });
    _beginTurn();
  }

  void _beginTurn() {
    final g = _game!;
    if (!_alive || g.isOver) return;
    if (g.current == 0) {
      _set(() {
        _awaitingRoll = true;
        _message = 'Your turn! Tap the dice';
      });
    } else {
      _cpuTurn();
    }
  }

  Future<int> _animateRoll() async {
    _set(() => _rolling = true);
    for (var i = 0; i < 8; i++) {
      _set(() => _dice = _rng.nextInt(6) + 1);
      await _wait(60);
    }
    final roll = _game!.rollDice();
    _set(() {
      _dice = roll;
      _rolling = false;
    });
    return roll;
  }

  Future<void> _humanRoll() async {
    if (!_awaitingRoll) return;
    _awaitingRoll = false;
    final g = _game!;
    final roll = await _animateRoll();
    if (!_alive) return;

    final movable = g.movableTokens(0, roll);
    if (movable.isEmpty) {
      _set(
        () => _message = roll == 6
            ? 'A 6, but nobody can move'
            : 'Rolled $roll - no moves',
      );
      await _wait(900);
      _endTurn(extraTurn: false);
    } else if (movable.map((t) => g.progress[0][t]).toSet().length == 1) {
      // One option, or all options are equivalent (e.g. every token in the yard).
      await _wait(300);
      await _doMove(0, movable.first, roll);
    } else {
      _set(() {
        _pendingRoll = roll;
        _pickable = movable.toSet();
        _message = 'Rolled $roll! Tap a bouncing piece';
      });
    }
  }

  Future<void> _onTokenTap(int token) async {
    final roll = _pendingRoll;
    if (roll == null || !_pickable.contains(token)) return;
    _set(() {
      _pendingRoll = null;
      _pickable = {};
    });
    await _doMove(0, token, roll);
  }

  Future<void> _cpuTurn() async {
    final g = _game!;
    final p = g.current;
    _set(() => _message = '${_name(p)} is thinking...');
    await _wait(600);
    if (!_alive) return;
    final roll = await _animateRoll();
    await _wait(380);
    if (!_alive) return;

    final movable = g.movableTokens(p, roll);
    if (movable.isEmpty) {
      _set(() => _message = '${_name(p)} rolled $roll - no moves');
      await _wait(700);
      _endTurn(extraTurn: false);
      return;
    }
    await _doMove(p, g.chooseAiToken(p, roll), roll);
  }

  Future<void> _doMove(int player, int token, int roll) async {
    final g = _game!;
    final from = g.progress[player][token];
    final result = g.move(player, token, roll); // state is final after this

    // Animate: keep captured tokens visible until the mover lands.
    for (final c in result.captured) {
      _override[(c.player, c.token)] = c.fromProgress;
    }
    _override[(player, token)] = from;
    for (final step in result.path) {
      if (!_alive) return;
      _set(() => _override[(player, token)] = step);
      await _wait(175);
    }
    _set(() {
      _override.clear();
      for (final c in result.captured) {
        _addBurst(
          BoardGeometry.tokenPoint(g, c.player, c.token, c.fromProgress),
          _seatColor(c.player),
        );
      }
      if (result.captured.isNotEmpty) {
        final victims = result.captured
            .map((c) => c.player == 0 ? 'you' : _name(c.player))
            .toSet()
            .join(', ');
        _message = player == 0
            ? 'Bonk! You sent $victims home!'
            : '${_name(player)} bonked $victims!';
      } else if (result.reachedFinish) {
        _message = player == 0
            ? 'A piece made it home!'
            : '${_name(player)} got a piece home!';
      }
    });

    if (g.isOver) {
      await _wait(500);
      _finish();
      return;
    }
    if (result.captured.isNotEmpty || result.reachedFinish) await _wait(700);
    _endTurn(extraTurn: result.extraTurn);
  }

  void _addBurst(Offset point, Color color) {
    final b = BoardBurst(_burstId++, point, color);
    _bursts.add(b);
    Future.delayed(
      const Duration(milliseconds: 800),
      () => _set(() => _bursts.remove(b)),
    );
  }

  void _endTurn({required bool extraTurn}) {
    final g = _game!;
    if (!_alive || g.isOver) return;
    if (extraTurn) {
      g.keepTurn();
      _set(
        () => _message = g.current == 0
            ? 'Bonus roll!'
            : '${_name(g.current)} rolls again',
      );
    } else {
      g.nextPlayer();
    }
    _set(() => _dice = null);
    _beginTurn();
  }

  Future<void> _finish() async {
    _set(() {
      _phase = _Phase.finished;
      _awaitingRoll = false;
      _pickable = {};
    });
    await _report(won: _game!.winner == 0);
  }

  /// Saves the result on the server. Fields are assigned directly (not via
  /// [_set]) so they are still updated during a forfeit, after [_alive] = false.
  Future<bool> _report({required bool won}) async {
    _saving = true;
    _resultError = null;
    _refresh();
    try {
      final r = await ApiService.instance.gameResult(won: won, stake: _stake);
      _result = r;
      _me = r.user;
      return true;
    } on ApiException catch (e) {
      _resultError = e.message;
      return false;
    } finally {
      _saving = false;
      _refresh();
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _confirmForfeit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassCard(
          solid: true,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CharacterView(
                member: Crew.byKey(_me.avatar),
                size: 110,
                mood: Mood.sad,
              ),
              Text('Leave the match?', style: YC.display(24)),
              const SizedBox(height: 8),
              Text(
                'Leaving now counts as a loss.\nYou will lose your ${fmtNum(_stake)} coin stake.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: YC.muted),
              ),
              const SizedBox(height: 18),
              ToyButton(
                colors: YC.aquaGradient,
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep playing'),
              ),
              const SizedBox(height: 10),
              ToyButton(
                colors: YC.coralGradient,
                height: 48,
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Forfeit'),
              ),
            ],
          ),
        ),
      ),
    );
    if (leave != true || !mounted) return;
    _alive = false; // stops the CPU loop
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await _report(won: false);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(content: Text('Could not record forfeit: $_resultError')),
      );
    }
    navigator.pop(_me);
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    return PopScope<UserProfile>(
      canPop: _phase != _Phase.playing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _phase == _Phase.playing) _confirmForfeit();
      },
      child: Scaffold(
        body: GameBackground(
          child: Stack(
            children: [
              Positioned.fill(
                child: SafeArea(
                  child: Column(
                    children: [
                      _TopBar(
                        title: _phase == _Phase.setup
                            ? 'Match setup'
                            : 'Pot ${fmtCompact(_stake * 2)}',
                        coins: _me.coins,
                        onBack: () => Navigator.maybePop(context, _me),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 350),
                          child: _phase == _Phase.setup
                              ? KeyedSubtree(
                                  key: const ValueKey('setup'),
                                  child: _buildSetup(),
                                )
                              : KeyedSubtree(
                                  key: const ValueKey('match'),
                                  child: _buildMatch(),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Result overlay covers the whole screen, top bar included.
              if (_phase == _Phase.finished)
                Positioned.fill(child: SafeArea(child: _buildResult())),
            ],
          ),
        ),
      ),
    );
  }

  // ---- setup -------------------------------------------------------------

  Widget _buildSetup() {
    final canAfford = _stake > 0 && _stake <= _me.coins;
    final lineup = _lineup(_players);
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
      children: [
        // versus banner
        GlassCard(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
          child: Column(
            children: [
              SizedBox(
                height: 120,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < lineup.length; i++) ...[
                      if (i == 1)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: 44,
                            left: 4,
                            right: 4,
                          ),
                          child: Text(
                            'VS',
                            style: YC.display(26, color: YC.sunny),
                          ),
                        ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (c, a) => ScaleTransition(
                          scale: CurvedAnimation(
                            parent: a,
                            curve: Curves.easeOutBack,
                          ),
                          child: c,
                        ),
                        child: Column(
                          key: ValueKey('${lineup[i].key}-$i'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CharacterView(
                              member: lineup[i],
                              tint:
                                  YC.seatColors[LudoGame.seatsFor(_players)[i]],
                              size: i == 0 ? 92 : 70,
                            ),
                            Text(
                              i == 0 ? 'You' : lineup[i].name,
                              style: YC.display(13, color: YC.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _SetupLabel('Players'),
        _Segmented(
          options: const [2, 3, 4],
          value: _players,
          label: (v) => '$v',
          onChanged: (v) => setState(() => _players = v),
        ),
        const SizedBox(height: 18),
        _SetupLabel('Pieces each'),
        _Segmented(
          options: const [2, 3, 4],
          value: _tokens,
          label: (v) => '$v',
          onChanged: (v) => setState(() => _tokens = v),
        ),
        const SizedBox(height: 18),
        _SetupLabel('Stake'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in AppConfig.stakeOptions)
              _StakeChip(
                amount: s,
                selected: s == _stake,
                enabled: s <= _me.coins,
                onTap: () => setState(() => _stake = s),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: canAfford
              ? Text.rich(
                  TextSpan(
                    style: YC.display(
                      15,
                      color: YC.muted,
                      weight: FontWeight.w500,
                    ),
                    children: [
                      const TextSpan(text: 'Win '),
                      TextSpan(
                        text: '+${fmtNum(_stake)}',
                        style: const TextStyle(color: Color(0xFF6BF0A0)),
                      ),
                      const TextSpan(text: '   ·   Lose '),
                      TextSpan(
                        text: '-${fmtNum(_stake)}',
                        style: const TextStyle(color: YC.coral),
                      ),
                    ],
                  ),
                )
              : Text(
                  'Not enough coins - visit the shop!',
                  style: YC.display(15, color: YC.coral),
                ),
        ),
        const SizedBox(height: 16),
        ToyButton(
          height: 66,
          depth: 8,
          colors: YC.playGradient,
          shimmer: true,
          onPressed: canAfford ? _start : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.play_arrow_rounded, size: 34),
              Text('START', style: YC.display(26, color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        GlassCard(
          radius: 18,
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.menu_book_rounded, color: YC.sunny),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Roll a 6 to leave your house. 6s, captures and getting a piece home give a bonus roll. '
                  'Star squares are safe. Exact roll to finish. First to bring every piece home wins!',
                  style: TextStyle(color: YC.muted, fontSize: 13, height: 1.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---- match -------------------------------------------------------------

  Widget _buildMatch() {
    final g = _game!;
    final currentColor = _seatColor(g.current);
    return LayoutBuilder(
      builder: (context, c) {
        final boardSize = min(
          c.maxWidth - 20,
          c.maxHeight - 250,
        ).clamp(240.0, 620.0);
        return Stack(
          children: [
            SizedBox(
              width: c.maxWidth,
              child: Column(
                children: [
                  _PlayerStrip(game: g, members: _members, name: _name),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: boardSize,
                    height: boardSize,
                    child: LudoBoard(
                      game: g,
                      members: _members,
                      displayOverride: Map.of(_override),
                      highlighted: _pickable,
                      onTokenTap: _onTokenTap,
                      bursts: List.of(_bursts),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: _SpeechBubble(
                            member: _members[g.current],
                            color: currentColor,
                            text: _message,
                            mine: g.current == 0,
                          ),
                        ),
                        DiceView(
                          value: _dice,
                          rolling: _rolling,
                          enabled: _awaitingRoll && g.current == 0,
                          color: currentColor,
                          onTap: _humanRoll,
                          size: 78,
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildResult() {
    final g = _game!;
    final won = g.winner == 0;
    final winner = _members[g.winner!];
    return Stack(
      children: [
        Positioned.fill(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 400),
            builder: (context, v, _) =>
                ColoredBox(color: Colors.black.withValues(alpha: 0.55 * v)),
          ),
        ),
        if (won) const Positioned.fill(child: Confetti()),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 650),
              curve: Curves.elasticOut,
              builder: (context, v, child) =>
                  Transform.scale(scale: 0.6 + 0.4 * v, child: child),
              child: GlassCard(
                solid: true,
                tint: won ? YC.sunny : YC.violet,
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CharacterView(
                          member: _members[0],
                          size: won ? 150 : 120,
                          mood: won ? Mood.happy : Mood.sad,
                        ),
                        if (!won)
                          CharacterView(
                            member: winner,
                            size: 90,
                            mood: Mood.happy,
                          ),
                      ],
                    ),
                    ShaderMask(
                      shaderCallback: (r) => LinearGradient(
                        colors: won
                            ? const [Color(0xFFFFF3A0), YC.sunny]
                            : const [Colors.white, YC.muted],
                      ).createShader(r),
                      child: Text(
                        won ? 'VICTORY!' : 'So close!',
                        style: YC.display(40, color: Colors.white),
                      ),
                    ),
                    Text(
                      won
                          ? 'Your crew rules the board'
                          : '${winner.name} wins this round',
                      style: const TextStyle(color: YC.muted),
                    ),
                    const SizedBox(height: 16),
                    if (_saving)
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: CircularProgressIndicator(color: YC.sunny),
                      )
                    else if (_resultError != null) ...[
                      Text(
                        _resultError!,
                        style: const TextStyle(color: YC.coral),
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: () => _report(won: won),
                        child: const Text('Retry saving result'),
                      ),
                    ] else if (_result != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Reward(
                            icon: const CoinIcon(size: 28),
                            value: _result!.coinChange,
                            color: _result!.coinChange >= 0
                                ? YC.coin
                                : YC.coral,
                          ),
                          const SizedBox(width: 12),
                          _Reward(
                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              color: YC.aqua,
                            ),
                            value: _result!.xpGained,
                            suffix: ' XP',
                            color: YC.aqua,
                          ),
                          if (_result!.leveledUp) ...[
                            const SizedBox(width: 12),
                            Pill('LEVEL ${_me.level}!'),
                          ],
                        ],
                      ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ToyButton(
                            colors: YC.violetGradient,
                            onPressed: _saving
                                ? null
                                : () => Navigator.pop(context, _me),
                            child: const Text('Lobby'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ToyButton(
                            colors: YC.playGradient,
                            shimmer: true,
                            onPressed: _saving || _resultError != null
                                ? null
                                : () => setState(() {
                                    _phase = _Phase.setup;
                                    _stake = _stake <= _me.coins
                                        ? _stake
                                        : _defaultStake();
                                  }),
                            child: const Text('Again!'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- pieces

class _TopBar extends StatelessWidget {
  final String title;
  final int coins;
  final VoidCallback onBack;
  const _TopBar({
    required this.title,
    required this.coins,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
    child: Row(
      children: [
        GestureDetector(
          onTap: onBack,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: YC.glassBorder),
            ),
            child: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        Expanded(
          child: Center(child: Text(title, style: YC.display(20))),
        ),
        CurrencyChip.coins(coins, compact: true),
      ],
    ),
  );
}

class _SetupLabel extends StatelessWidget {
  final String text;
  const _SetupLabel(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: YC.display(13, color: YC.muted).copyWith(letterSpacing: 2),
    ),
  );
}

/// Pill-shaped segmented selector with a sliding highlight.
class _Segmented extends StatelessWidget {
  final List<int> options;
  final int value;
  final String Function(int) label;
  final ValueChanged<int> onChanged;

  const _Segmented({
    required this.options,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final index = options.indexOf(value);
    return Container(
      height: 54,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(color: YC.glassBorder),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: const LinearGradient(colors: YC.aquaGradient),
                    boxShadow: [
                      BoxShadow(
                        color: YC.aqua.withValues(alpha: 0.5),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (final o in options)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(o),
                        child: Center(
                          child: Text(
                            label(o),
                            style: YC.display(
                              20,
                              color: o == value ? Colors.white : YC.muted,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StakeChip extends StatelessWidget {
  final int amount;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  const _StakeChip({
    required this.amount,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedScale(
        scale: selected ? 1.08 : 1,
        duration: const Duration(milliseconds: 200),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: selected
                ? const LinearGradient(colors: YC.playGradient)
                : null,
            color: selected
                ? null
                : Colors.black.withValues(alpha: enabled ? 0.3 : 0.15),
            border: Border.all(
              color: selected ? Colors.white54 : YC.glassBorder,
              width: 1.5,
            ),
          ),
          child: Opacity(
            opacity: enabled ? 1 : 0.35,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CoinIcon(size: 22),
                const SizedBox(width: 6),
                Text(
                  fmtCompact(amount),
                  style: YC.display(
                    16,
                    color: selected ? Colors.white : YC.coin,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerStrip extends StatelessWidget {
  final LudoGame game;
  final List<CrewMember> members;
  final String Function(int) name;
  const _PlayerStrip({
    required this.game,
    required this.members,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 62,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var p = 0; p < game.playerCount; p++)
            Flexible(
              child: AnimatedScale(
                scale: game.current == p && !game.isOver ? 1.06 : 0.94,
                duration: const Duration(milliseconds: 250),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: game.current == p && !game.isOver
                        ? YC.seatColors[game.seats[p]].withValues(alpha: 0.28)
                        : Colors.black.withValues(alpha: 0.25),
                    border: Border.all(
                      color: YC.seatColors[game.seats[p]],
                      width: game.current == p && !game.isOver ? 2.5 : 1,
                    ),
                    boxShadow: game.current == p && !game.isOver
                        ? [
                            BoxShadow(
                              color: YC.seatColors[game.seats[p]].withValues(
                                alpha: 0.5,
                              ),
                              blurRadius: 14,
                            ),
                          ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CharacterView(
                        member: members[p],
                        tint: YC.seatColors[game.seats[p]],
                        size: 44,
                        shadow: false,
                        animate: game.current == p,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        // Scale the name + progress dots down on narrow
                        // 4-player strips instead of overflowing.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name(p),
                                overflow: TextOverflow.ellipsis,
                                style: YC.display(13),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var t = 0; t < game.tokensPerPlayer; t++)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(right: 3),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: t < game.finishedCount(p)
                                            ? YC.seatColors[game.seats[p]]
                                            : Colors.white24,
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  final CrewMember member;
  final Color color;
  final String text;
  final bool mine;
  const _SpeechBubble({
    required this.member,
    required this.color,
    required this.text,
    required this.mine,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CharacterView(member: member, tint: color, size: 56, shadow: false),
        Flexible(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (c, a) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                scale: Tween(begin: 0.85, end: 1.0).animate(a),
                alignment: Alignment.centerLeft,
                child: c,
              ),
            ),
            child: Container(
              key: ValueKey(text),
              margin: const EdgeInsets.only(left: 4, right: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: mine
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.88),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
                border: Border.all(color: color, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.4),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Text(
                text,
                style: YC.display(14, color: YC.ink, weight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Reward extends StatelessWidget {
  final Widget icon;
  final int value;
  final String suffix;
  final Color color;
  const _Reward({
    required this.icon,
    required this.value,
    required this.color,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(999),
      color: Colors.black.withValues(alpha: 0.3),
      border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 6),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.toDouble()),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => Text(
            '${v >= 0 ? '+' : ''}${fmtNum(v.round())}$suffix',
            style: YC.display(20, color: color),
          ),
        ),
      ],
    ),
  );
}
