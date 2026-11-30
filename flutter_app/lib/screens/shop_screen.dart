import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../config.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../services/payment_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_background.dart';
import '../widgets/toy_button.dart';

/// Shop with placeholder purchase buttons. Payments are NOT implemented -
/// see PaymentService for what a real implementation must do.
class ShopScreen extends StatefulWidget {
  final UserProfile profile;
  const ShopScreen({super.key, required this.profile});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late UserProfile _me = widget.profile;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    // Keep balances live here too (e.g. admin grants while the shop is open).
    _poll = Timer.periodic(AppConfig.profilePollInterval, (_) async {
      try {
        final p = await ApiService.instance.profile();
        if (mounted) setState(() => _me = p);
      } on ApiException {
        // Home screen handles auth / offline states.
      }
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _buy(
    ShopPack pack,
    Future<void> Function(ShopPack) method,
  ) async {
    try {
      await method(pack);
    } on PaymentNotAvailable catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: GlassCard(
            solid: true,
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CharacterView(member: Crew.byKey('robot'), size: 110),
                Text('Coming soon!', style: YC.display(26)),
                const SizedBox(height: 8),
                Text(
                  e.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: YC.muted),
                ),
                const SizedBox(height: 18),
                ToyButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pay = PaymentService.instance;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Shop')),
      body: GameBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CurrencyChip.coins(_me.coins),
                  const SizedBox(width: 10),
                  CurrencyChip.gems(_me.gems),
                ],
              ),
              const SizedBox(height: 14),
              GlassCard(
                tint: YC.sunny,
                radius: 18,
                padding: const EdgeInsets.all(12),
                child: const Row(
                  children: [
                    Icon(Icons.construction_rounded, color: YC.sunny),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Purchases are not enabled in this build yet.',
                        style: TextStyle(color: YC.sunny),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (var i = 0; i < PaymentService.packs.length; i++)
                EnterAnimation(
                  delayMs: 60 * i,
                  child: _PackCard(
                    pack: PaymentService.packs[i],
                    best: PaymentService.packs[i].productId == 'yc_coins_large',
                    onStore: () =>
                        _buy(PaymentService.packs[i], pay.buyWithStore),
                    onFib: () => _buy(PaymentService.packs[i], pay.buyWithFib),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  final ShopPack pack;
  final bool best;
  final VoidCallback onStore;
  final VoidCallback onFib;

  const _PackCard({
    required this.pack,
    required this.best,
    required this.onStore,
    required this.onFib,
  });

  @override
  Widget build(BuildContext context) {
    final isGem = pack.gems > 0;
    final accent = isGem ? YC.gem : YC.coin;
    final count = isGem
        ? (pack.gems >= 500 ? 3 : 1)
        : (pack.coins >= 100000 ? 3 : (pack.coins >= 30000 ? 2 : 1));
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GlassCard(
            tint: accent,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    // stacked icons
                    SizedBox(
                      width: 72,
                      height: 60,
                      child: Stack(
                        children: [
                          for (var k = 0; k < count; k++)
                            Positioned(
                              left: 6.0 + k * 14,
                              top: 14.0 - k * 7,
                              child: isGem
                                  ? const GemIcon(size: 40)
                                  : const CoinIcon(size: 40),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(pack.title, style: YC.display(18)),
                          Text(
                            isGem
                                ? '${fmtNum(pack.gems)} gems'
                                : '${fmtNum(pack.coins)} coins',
                            style: YC.display(
                              16,
                              color: accent,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.black.withValues(alpha: 0.3),
                      ),
                      child: Text(pack.displayPrice, style: YC.display(18)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ToyButton(
                        height: 44,
                        depth: 5,
                        radius: 14,
                        colors: YC.aquaGradient,
                        onPressed: onStore,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.shopping_bag_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'App Store / Play',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ToyButton(
                        height: 44,
                        depth: 5,
                        radius: 14,
                        colors: YC.violetGradient,
                        onPressed: onFib,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.account_balance_rounded, size: 18),
                            SizedBox(width: 6),
                            Text(
                              'Pay with FIB',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (best)
            const Positioned(
              top: -10,
              right: 16,
              child: Pill('BEST VALUE', colors: YC.coralGradient),
            ),
        ],
      ),
    );
  }
}
