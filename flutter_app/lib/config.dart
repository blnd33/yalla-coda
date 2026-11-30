/// App-wide configuration.
///
/// Where is the backend?
///  * Android emulator: `10.0.2.2` is the emulator's alias for your PC's
///    localhost, so the default below works out of the box with XAMPP.
///  * iOS simulator:    use `http://localhost/yalla-coda/backend`.
///  * REAL phone:       use your PC's LAN IP, e.g.
///    `http://192.168.1.50/yalla-coda/backend` (run `ipconfig` on Windows to
///    find it). The phone must be on the same Wi-Fi and Windows Firewall must
///    allow Apache (httpd.exe) on private networks.
///
/// You can also override it without editing this file:
///   flutter run --dart-define=API_BASE_URL=http://192.168.1.50/yalla-coda/backend
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2/yalla-coda/backend',
  );

  /// How often the home screen re-reads the profile (admin changes show up
  /// in the app within this time).
  static const Duration profilePollInterval = Duration(seconds: 3);

  static const Duration requestTimeout = Duration(seconds: 10);

  /// Coin stakes the player can choose before a match.
  static const List<int> stakeOptions = [50, 100, 250, 500, 1000, 5000, 10000];
}
