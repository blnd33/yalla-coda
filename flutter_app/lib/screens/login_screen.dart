import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../config.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_background.dart';
import '../widgets/toy_button.dart';
import 'home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = await ApiService.instance.login(
        username: _user.text.trim(),
        password: _pass.text,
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
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const EnterAnimation(
                        child: Center(child: LogoMark(size: 70)),
                      ),
                      const SizedBox(height: 16),
                      const EnterAnimation(
                        delayMs: 80,
                        child: Center(child: Wordmark(size: 42)),
                      ),
                      const SizedBox(height: 8),
                      EnterAnimation(
                        delayMs: 140,
                        child: Text(
                          'Ludo night with your crew',
                          textAlign: TextAlign.center,
                          style: YC.display(
                            16,
                            color: YC.muted,
                            weight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 58),
                      EnterAnimation(
                        delayMs: 220,
                        child: PeekingCrew(
                          crew: const ['owl', 'fox', 'robot'],
                          child: GlassCard(
                            padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  controller: _user,
                                  decoration: const InputDecoration(
                                    labelText: 'Username or email',
                                    prefixIcon: Icon(Icons.person_rounded),
                                  ),
                                  textInputAction: TextInputAction.next,
                                  autocorrect: false,
                                  validator: (v) => (v ?? '').trim().isEmpty
                                      ? 'Enter your username'
                                      : null,
                                ),
                                const SizedBox(height: 14),
                                TextFormField(
                                  controller: _pass,
                                  obscureText: _hide,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: const Icon(Icons.lock_rounded),
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        _hide
                                            ? Icons.visibility_rounded
                                            : Icons.visibility_off_rounded,
                                      ),
                                      onPressed: () =>
                                          setState(() => _hide = !_hide),
                                    ),
                                  ),
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: (v) => (v ?? '').isEmpty
                                      ? 'Enter your password'
                                      : null,
                                ),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 250),
                                  child: _error == null
                                      ? const SizedBox(width: double.infinity)
                                      : Padding(
                                          padding: const EdgeInsets.only(
                                            top: 14,
                                          ),
                                          child: _ErrorBanner(_error!),
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      EnterAnimation(
                        delayMs: 320,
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
                              : const Text("LET'S PLAY"),
                        ),
                      ),
                      const SizedBox(height: 12),
                      EnterAnimation(
                        delayMs: 400,
                        child: TextButton(
                          onPressed: _busy
                              ? null
                              : () => Navigator.of(context)
                                    .push(softRoute(const RegisterScreen())),
                          child: const Text('New here? Create an account'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Server: ${AppConfig.apiBaseUrl}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: YC.muted, fontSize: 11),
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

class _ErrorBanner extends StatelessWidget {
  final String text;
  const _ErrorBanner(this.text);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: YC.coral.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: YC.coral.withValues(alpha: 0.5)),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline_rounded, color: YC.coral, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: const TextStyle(color: Color(0xFFFFB3C1))),
        ),
      ],
    ),
  );
}

/// A few crew members peeking over the top edge of [child].
class PeekingCrew extends StatelessWidget {
  final List<String> crew;
  final Widget child;
  final double size;
  const PeekingCrew({
    super.key,
    required this.crew,
    required this.child,
    this.size = 70,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -size * 0.66,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < crew.length; i++)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size * 0.06),
                  child: Transform.translate(
                    offset: Offset(0, i == 1 ? -size * 0.12 : 0),
                    child: CharacterView(
                      member: Crew.byKey(crew[i]),
                      size: i == 1 ? size * 1.12 : size,
                      shadow: false,
                    ),
                  ),
                ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
