import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yalla_coda/characters/character_view.dart';
import 'package:yalla_coda/characters/crew.dart';
import 'package:yalla_coda/screens/intro_screen.dart';
import 'package:yalla_coda/theme.dart';

void main() {
  test('every backend avatar key has a crew member', () {
    // Must match AVATARS in backend/config/db.php
    const backend = [
      'fox',
      'owl',
      'cat',
      'panda',
      'lion',
      'frog',
      'robot',
      'alien',
    ];
    expect(Crew.all.map((c) => c.key).toList(), backend);
    expect(Crew.all.map((c) => c.name).toSet().length, Crew.all.length);
  });

  test('opponents never copy the human character', () {
    for (final m in Crew.all) {
      final ops = Crew.opponentsFor(m.key, 3);
      expect(ops.length, 3);
      expect(ops.any((o) => o.key == m.key), isFalse);
    }
  });

  testWidgets('all characters render in every mood and size', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            for (final m in Crew.all)
              for (final mood in Mood.values)
                for (final size in [20.0, 64.0])
                  CharacterView(
                    member: m,
                    mood: mood,
                    size: size,
                    tint: size < 30 ? YC.coral : null,
                  ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(
      find.byType(CharacterView),
      findsNWidgets(Crew.all.length * Mood.values.length * 2),
    );
  });

  testWidgets('intro plays and then hands over', (tester) async {
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: YC.theme(),
        home: IntroScreen(onDone: () => done = true),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(done, isFalse);
    await tester.pump(const Duration(seconds: 3));
    expect(done, isTrue);
  });
}
