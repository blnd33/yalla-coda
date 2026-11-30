import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../config.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_background.dart';
import '../widgets/toy_button.dart';
import 'crew_screen.dart';
import 'login_screen.dart';
import 'ludo_screen.dart';
import 'shop_screen.dart';

/// Lobby. Polls profile.php every few seconds so changes made in the admin
/// panel (coins, gems, level, ban) show up automatically.
class HomeScreen extends StatefulWidget {
  final UserProfile initialProfile;
  const HomeScreen({super.key, required this.initialProfile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late UserProfile _me = widget.initialProfile;
  Timer? _poll;
  bool _online = true;
  bool _polling = false;
  bool _cheer = false;
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startPolling();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poll?.cancel();
    _float.dispose();
    super.dispose();
  }

  /// Pause polling while the app is in the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startPolling();
    } else if (state == AppLifecycleState.paused) {
      _poll?.cancel();
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _refresh();
    _poll = Timer.periodic(AppConfig.profilePollInterval, (_) => _refresh());
  }

  Future<void> _refresh() async {
    if (_polling) return;
    _polling = true;
    try {
      final fresh = await ApiService.instance.profile();
      if (!mounted) return;
      _announceChanges(_me, fresh);
      setState(() {
        _me = fresh;
        _online = true;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isUnauthorized) {
        _goToLogin('Your session ended. Please log in again.');
      } else {
        setState(() => _online = false);
      }
    } finally {
      _polling = false;
    }
  }

  /// Tell the player when something changed outside the app (e.g. admin grant).
  void _announceChanges(UserProfile old, UserProfile now) {
    final parts = <String>[];
    if (now.coins != old.coins) {
      parts.add(
        '${now.coins > old.coins ? '+' : ''}${fmtNum(now.coins - old.coins)} coins',
      );
    }
    if (now.gems != old.gems) {
      parts.add(
        '${now.gems > old.gems ? '+' : ''}${fmtNum(now.gems - old.gems)} gems',
      );
    }
    if (now.level != old.level) parts.add('level ${now.level}');
    if (parts.isEmpty) return;
    final gained =
        now.coins > old.coins || now.gems > old.gems || now.level > old.level;
    if (gained) _celebrate();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                gained ? Icons.celebration_rounded : Icons.info_outline_rounded,
                color: YC.sunny,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text('Account updated: ${parts.join(' · ')}')),
            ],
          ),
        ),
      );
  }

  void _celebrate() {
    setState(() => _cheer = true);
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (mounted) setState(() => _cheer = false);
    });
  }

  Future<void> _goToLogin([String? message]) async {
    _poll?.cancel();
    await ApiService.instance.logout();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context)
        .pushAndRemoveUntil(softRoute(const LoginScreen()), (_) => false);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _play() async {
    _poll?.cancel(); // the game screen reports its own result
    final updated = await Navigator.of(context)
        .push<UserProfile>(softRoute(LudoScreen(profile: _me)));
    if (!mounted) return;
    if (updated != null) setState(() => _me = updated);
    _startPolling();
  }

  Future<void> _openCrew() async {
    final updated = await Navigator.of(context)
        .push<UserProfile>(softRoute(CrewScreen(profile: _me)));
    if (updated != null && mounted) setState(() => _me = updated);
  }

  void _openShop() =>
      Navigator.of(context).push(softRoute(ShopScreen(profile: _me)));

  @override
  Widget build(BuildContext context) {
    final me = _me;
    final member = Crew.byKey(me.avatar);
    final levelBase = me.level <= 1 ? 0 : 100 * (me.level - 1) * (me.level - 1);
    final span = max(1, me.xpNextLevel - levelBase);
    final levelProgress = ((me.xp - levelBase) / span).clamp(0.0, 1.0);

    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: LayoutBuilder(
              builder: (context, box) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                      child: Column(
                        children: [
                          // ---- top bar
                          EnterAnimation(
                            from: const Offset(0, -0.4),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: _openCrew,
                                  child: AvatarBadge(
                                    avatar: me.avatar,
                                    size: 54,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              me.username,
                                              style: YC.display(20),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Pill('LV ${me.level}'),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      _XpBar(
                                        progress: levelProgress,
                                        label:
                                            '${fmtNum(me.xp)} / ${fmtNum(me.xpNextLevel)} XP',
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _RoundIconButton(
                                  icon: Icons.logout_rounded,
                                  tooltip: 'Log out',
                                  onTap: () => _goToLogin(),
                                  badgeColor: _online
                                      ? const Color(0xFF4ADE80)
                                      : YC.coral,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          EnterAnimation(
                            delayMs: 80,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CurrencyChip.coins(
                                  me.coins,
                                  compact: true,
                                  onAdd: me.isBanned ? null : _openShop,
                                ),
                                CurrencyChip.gems(
                                  me.gems,
                                  compact: true,
                                  onAdd: me.isBanned ? null : _openShop,
                                ),
                              ],
                            ),
                          ),

                          // ---- hero stage
                          SizedBox(
                            height: min(box.maxWidth * 0.8, 320),
                            child: _HeroStage(
                              member: member,
                              float: _float,
                              mood: me.isBanned
                                  ? Mood.sad
                                  : (_cheer ? Mood.happy : Mood.idle),
                              onTap: _openCrew,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Column(
                              key: ValueKey(member.key),
                              children: [
                                Text(
                                  member.name,
                                  style: YC.display(26, color: member.color),
                                ),
                                Text(
                                  member.tagline,
                                  style: const TextStyle(color: YC.muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // ---- stats
                          EnterAnimation(
                            delayMs: 160,
                            child: Row(
                              children: [
                                _StatTile(
                                  icon: Icons.casino_rounded,
                                  color: YC.aqua,
                                  label: 'Played',
                                  value: fmtNum(me.gamesPlayed),
                                ),
                                const SizedBox(width: 10),
                                _StatTile(
                                  icon: Icons.emoji_events_rounded,
                                  color: YC.sunny,
                                  label: 'Won',
                                  value: fmtNum(me.gamesWon),
                                ),
                                const SizedBox(width: 10),
                                _StatTile(
                                  icon: Icons.trending_up_rounded,
                                  color: YC.coral,
                                  label: 'Win rate',
                                  value: '${(me.winRate * 100).round()}%',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // ---- actions
                          if (me.isBanned)
                            const _BannedNotice()
                          else ...[
                            EnterAnimation(
                              delayMs: 240,
                              child: ToyButton(
                                height: 70,
                                depth: 8,
                                radius: 24,
                                colors: YC.playGradient,
                                shimmer: true,
                                onPressed: _play,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.casino_rounded, size: 32),
                                    const SizedBox(width: 10),
                                    Text(
                                      'PLAY LUDO',
                                      style: YC.display(
                                        26,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            EnterAnimation(
                              delayMs: 320,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: ToyButton(
                                      colors: YC.violetGradient,
                                      onPressed: _openShop,
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.storefront_rounded),
                                          SizedBox(width: 8),
                                          Text('Shop'),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ToyButton(
                                      colors: YC.aquaGradient,
                                      onPressed: _openCrew,
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.groups_rounded),
                                          SizedBox(width: 8),
                                          Text('Crew'),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Character on a glowing podium with coins, gems and dice floating around.
class _HeroStage extends StatelessWidget {
  final CrewMember member;
  final Animation<double> float;
  final Mood mood;
  final VoidCallback onTap;

  const _HeroStage({
    required this.member,
    required this.float,
    required this.mood,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;
        final charSize = h * 0.62;
        return GestureDetector(
          onTap: onTap,
          child: AnimatedBuilder(
            animation: float,
            builder: (context, _) {
              final t = float.value * 2 * pi;
              Widget floater(
                Widget w,
                double x,
                double y,
                double phase,
                double amp,
              ) => Positioned(
                left: c.maxWidth / 2 + x * c.maxWidth / 2 - 18,
                top: h * y + sin(t + phase) * amp,
                child: Transform.rotate(
                  angle: sin(t * 0.5 + phase) * 0.3,
                  child: w,
                ),
              );
              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  // spotlight
                  Positioned(
                    top: 0,
                    child: Container(
                      width: h * 1.1,
                      height: h * 1.1,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            member.color.withValues(alpha: 0.35),
                            member.color.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // podium
                  Positioned(
                    bottom: h * 0.06,
                    child: Column(
                      children: [
                        Container(
                          width: charSize * 1.25,
                          height: charSize * 0.28,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.elliptical(
                                charSize * 0.63,
                                charSize * 0.14,
                              ),
                            ),
                            gradient: const LinearGradient(
                              colors: [Color(0xFF8C6BFF), Color(0xFF5B3CC4)],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: YC.violet.withValues(alpha: 0.6),
                                blurRadius: 30,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: h * 0.12,
                    child: CharacterView(
                      member: member,
                      size: charSize,
                      mood: mood,
                    ),
                  ),
                  floater(const CoinIcon(size: 34), -0.78, 0.18, 0, 8),
                  floater(const GemIcon(size: 30), 0.72, 0.1, 1.5, 10),
                  floater(const CoinIcon(size: 24), 0.82, 0.55, 3, 6),
                  floater(const LogoMark(size: 34), -0.86, 0.6, 4.2, 9),
                  Positioned(
                    right: 4,
                    bottom: h * 0.08,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        color: Colors.black.withValues(alpha: 0.3),
                        border: Border.all(color: YC.glassBorder),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.swap_horiz_rounded,
                            size: 16,
                            color: YC.muted,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Change',
                            style: TextStyle(color: YC.muted, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _XpBar extends StatelessWidget {
  final double progress;
  final String label;
  const _XpBar({required this.progress, required this.label});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          height: 16,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            color: Colors.black.withValues(alpha: 0.35),
            border: Border.all(color: YC.glassBorder),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, v, _) => FractionallySizedBox(
                widthFactor: max(0.06, v),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF6BF0A0), YC.aqua],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(label, style: YC.display(10, weight: FontWeight.w600)),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color? badgeColor;
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.1),
              border: Border.all(color: YC.glassBorder),
            ),
            child: Icon(icon, color: YC.text, size: 22),
          ),
          if (badgeColor != null)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: badgeColor,
                  border: Border.all(color: YC.bg, width: 2),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _StatTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: GlassCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(value, style: YC.display(20)),
          Text(label, style: const TextStyle(color: YC.muted, fontSize: 12)),
        ],
      ),
    ),
  );
}

class _BannedNotice extends StatelessWidget {
  const _BannedNotice();

  @override
  Widget build(BuildContext context) => GlassCard(
    tint: YC.coral,
    child: Column(
      children: [
        const Icon(Icons.block_rounded, color: YC.coral, size: 44),
        const SizedBox(height: 8),
        Text('Account suspended', style: YC.display(22, color: YC.coral)),
        const SizedBox(height: 6),
        const Text(
          'This account has been banned by an administrator. '
          'If you think this is a mistake, contact support.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
