import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_background.dart';
import '../widgets/toy_button.dart';
import 'home_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  final _pager = PageController(viewportFraction: 0.4, initialPage: 0);
  int _pick = 0;
  bool _busy = false;
  String? _error;

  static final _userRe = RegExp(r'^[A-Za-z0-9_]{3,20}$');
  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    for (final c in [_user, _email, _pass, _pass2]) {
      c.dispose();
    }
    _pager.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = await ApiService.instance.register(
        username: _user.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        password: _pass.text,
        avatar: Crew.all[_pick].key,
      );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        softRoute(HomeScreen(initialProfile: profile)),
        (_) => false,
      );
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final picked = Crew.all[_pick];
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Join the crew')),
      body: GameBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Pick your character',
                        textAlign: TextAlign.center,
                        style: YC.display(18, color: YC.muted),
                      ),
                      const SizedBox(height: 6),
                      // ---- character carousel
                      SizedBox(
                        height: 160,
                        child: PageView.builder(
                          controller: _pager,
                          itemCount: Crew.all.length,
                          onPageChanged: (i) => setState(() => _pick = i),
                          itemBuilder: (context, i) => AnimatedBuilder(
                            animation: _pager,
                            builder: (context, child) {
                              final page =
                                  _pager.hasClients &&
                                      _pager.position.haveDimensions
                                  ? (_pager.page ?? _pick.toDouble())
                                  : _pick.toDouble();
                              final d = (page - i).abs().clamp(0.0, 1.0);
                              return Opacity(
                                opacity: 1 - d * 0.5,
                                child: Transform.scale(
                                  scale: 1 - d * 0.35,
                                  child: child,
                                ),
                              );
                            },
                            child: GestureDetector(
                              onTap: () => _pager.animateToPage(
                                i,
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                              ),
                              child: Center(
                                child: CharacterView(
                                  member: Crew.all[i],
                                  size: 140,
                                  mood: i == _pick ? Mood.happy : Mood.idle,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (c, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.3),
                              end: Offset.zero,
                            ).animate(a),
                            child: c,
                          ),
                        ),
                        child: Column(
                          key: ValueKey(picked.key),
                          children: [
                            Text(
                              picked.name,
                              style: YC.display(26, color: picked.color),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              picked.tagline,
                              style: const TextStyle(color: YC.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: EnterAnimation(
                          delayMs: 120,
                          child: GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  controller: _user,
                                  decoration: const InputDecoration(
                                    labelText: 'Username',
                                    helperText: '3-20 letters, numbers or _',
                                    prefixIcon: Icon(Icons.person_rounded),
                                  ),
                                  autocorrect: false,
                                  validator: (v) =>
                                      _userRe.hasMatch((v ?? '').trim())
                                      ? null
                                      : '3-20 letters, numbers or _',
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email (optional)',
                                    prefixIcon: Icon(Icons.mail_rounded),
                                  ),
                                  autocorrect: false,
                                  validator: (v) {
                                    final s = (v ?? '').trim();
                                    return s.isEmpty || _emailRe.hasMatch(s)
                                        ? null
                                        : 'Enter a valid email';
                                  },
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _pass,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(Icons.lock_rounded),
                                  ),
                                  validator: (v) => (v ?? '').length < 6
                                      ? 'At least 6 characters'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _pass2,
                                  obscureText: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Confirm password',
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                    ),
                                  ),
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: (v) => v != _pass.text
                                      ? 'Passwords do not match'
                                      : null,
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    _error!,
                                    style: const TextStyle(
                                      color: Color(0xFFFFB3C1),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: ToyButton(
                          colors: YC.playGradient,
                          shimmer: true,
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.card_giftcard_rounded),
                                    const SizedBox(width: 8),
                                    Text(
                                      'PLAY AS ${picked.name.toUpperCase()}',
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const CoinIcon(size: 18),
                          Text(
                            ' 1,000 coins  ',
                            style: YC.display(
                              14,
                              color: YC.coin,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const GemIcon(size: 18),
                          Text(
                            ' 50 gems welcome gift',
                            style: YC.display(
                              14,
                              color: YC.gem,
                              weight: FontWeight.w500,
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
        ),
      ),
    );
  }
}
