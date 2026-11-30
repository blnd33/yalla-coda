import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models/user_profile.dart';
import 'screens/home_screen.dart';
import 'screens/intro_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_service.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/game_background.dart';
import 'widgets/toy_button.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await ApiService.instance.init();
  runApp(const YallaCodaApp());
}

class YallaCodaApp extends StatelessWidget {
  const YallaCodaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Yalla Coda',
      debugShowCheckedModeBanner: false,
      theme: YC.theme(),
      home: const _Launcher(),
    );
  }
}

/// Plays the intro while the saved session is checked in the background.
class _Launcher extends StatefulWidget {
  const _Launcher();

  @override
  State<_Launcher> createState() => _LauncherState();
}

class _LauncherState extends State<_Launcher> {
  final Future<UserProfile?> _session = restoreSession();

  @override
  void initState() {
    super.initState();
    // Mark a possible error as handled now; AuthGate still receives it later.
    _session.catchError((_) => null);
  }

  @override
  Widget build(BuildContext context) {
    return IntroScreen(
      onDone: () =>
          Navigator.of(context)
              .pushReplacement(softRoute(AuthGate(session: _session))),
    );
  }
}

/// Returns the profile for a saved token, null if the user must log in,
/// or throws ApiException when the server can't be reached.
Future<UserProfile?> restoreSession() async {
  if (!ApiService.instance.hasToken) return null;
  try {
    return await ApiService.instance.profile();
  } on ApiException catch (e) {
    if (e.isUnauthorized) return null;
    rethrow;
  }
}

/// Opens Home if a saved token still works, otherwise Login.
class AuthGate extends StatefulWidget {
  final Future<UserProfile?>? session;
  const AuthGate({super.key, this.session});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<UserProfile?> _check = widget.session ?? restoreSession();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserProfile?>(
      future: _check,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: GameBackground(
              child: Center(child: CircularProgressIndicator(color: YC.aqua)),
            ),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            body: GameBackground(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: GlassCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 52,
                          color: YC.muted,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Can\'t reach the game server',
                          style: YC.display(20),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${snap.error}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: YC.muted),
                        ),
                        const SizedBox(height: 20),
                        ToyButton(
                          onPressed: () =>
                              setState(() => _check = restoreSession()),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        final user = snap.data;
        return user == null
            ? const LoginScreen()
            : HomeScreen(initialProfile: user);
      },
    );
  }
}
