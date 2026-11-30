/// A player's profile as returned by the backend (never contains secrets).
class UserProfile {
  final int id;
  final String username;
  final String? email;
  final String avatar;
  final int coins;
  final int gems;
  final int level;
  final int xp;
  final int xpNextLevel;
  final int gamesPlayed;
  final int gamesWon;
  final String status;

  const UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.avatar,
    required this.coins,
    required this.gems,
    required this.level,
    required this.xp,
    required this.xpNextLevel,
    required this.gamesPlayed,
    required this.gamesWon,
    required this.status,
  });

  bool get isBanned => status == 'banned';

  double get winRate => gamesPlayed == 0 ? 0 : gamesWon / gamesPlayed;

  static int _int(dynamic v) => v is int ? v : int.tryParse('$v') ?? 0;

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    id: _int(j['id']),
    username: '${j['username'] ?? ''}',
    email: j['email'] as String?,
    avatar: '${j['avatar'] ?? 'fox'}',
    coins: _int(j['coins']),
    gems: _int(j['gems']),
    level: _int(j['level']),
    xp: _int(j['xp']),
    xpNextLevel: _int(j['xp_next_level']),
    gamesPlayed: _int(j['games_played']),
    gamesWon: _int(j['games_won']),
    status: '${j['status'] ?? 'active'}',
  );
}

/// Result of POST game_result.php.
class GameResult {
  final bool won;
  final int coinChange;
  final int xpGained;
  final bool leveledUp;
  final UserProfile user;

  const GameResult({
    required this.won,
    required this.coinChange,
    required this.xpGained,
    required this.leveledUp,
    required this.user,
  });
}
