import 'package:material_ui/material_ui.dart';

/// The Coda Crew - Yalla Coda's original mascots.
///
/// Every character is drawn in code (see character_painter.dart), so there
/// are no image assets. Each key matches an `avatar` value stored in the
/// backend (`AVATARS` in backend/config/db.php).
enum Species { fox, owl, cat, panda, lion, frog, robot, alien }

class CrewMember {
  final String key;
  final String name;
  final String tagline;
  final Species species;
  final Color color;

  const CrewMember({
    required this.key,
    required this.name,
    required this.tagline,
    required this.species,
    required this.color,
  });
}

class Crew {
  static const List<CrewMember> all = [
    CrewMember(
      key: 'fox',
      name: 'Zippy',
      tagline: 'Quick paws, quicker rolls.',
      species: Species.fox,
      color: Color(0xFFFF8A3D),
    ),
    CrewMember(
      key: 'owl',
      name: 'Prof. Hoot',
      tagline: 'Has calculated every move.',
      species: Species.owl,
      color: Color(0xFF9B7BFF),
    ),
    CrewMember(
      key: 'cat',
      name: 'Mochi',
      tagline: 'Always lands on safe squares.',
      species: Species.cat,
      color: Color(0xFFFF7EB6),
    ),
    CrewMember(
      key: 'panda',
      name: 'Bamboo',
      tagline: 'Chill, cuddly, unbeatable.',
      species: Species.panda,
      color: Color(0xFFF1F0FA),
    ),
    CrewMember(
      key: 'lion',
      name: 'Sol',
      tagline: 'Rules the board with a roar.',
      species: Species.lion,
      color: Color(0xFFFFC23D),
    ),
    CrewMember(
      key: 'frog',
      name: 'Hopper',
      tagline: 'Hops six squares in one leap.',
      species: Species.frog,
      color: Color(0xFF4ADE80),
    ),
    CrewMember(
      key: 'robot',
      name: 'Bolt',
      tagline: 'Computes the perfect roll.',
      species: Species.robot,
      color: Color(0xFF60A5FA),
    ),
    CrewMember(
      key: 'alien',
      name: 'Zorp',
      tagline: 'Came for the dice, stayed for the coins.',
      species: Species.alien,
      color: Color(0xFFB8F04A),
    ),
  ];

  static CrewMember byKey(String key) =>
      all.firstWhere((c) => c.key == key, orElse: () => all.first);

  /// Opponent characters for the computer players: never the same species
  /// as the human, always the same order so bots feel like "regulars".
  static List<CrewMember> opponentsFor(String humanKey, int count) {
    const order = [
      'robot',
      'owl',
      'lion',
      'frog',
      'alien',
      'fox',
      'cat',
      'panda',
    ];
    return order.where((k) => k != humanKey).take(count).map(byKey).toList();
  }
}
