import 'package:material_ui/material_ui.dart';

import '../characters/character_view.dart';
import '../characters/crew.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/game_background.dart';
import '../widgets/toy_button.dart';

/// Meet the Coda Crew and choose your character.
/// Pops with the updated profile when a new character was saved.
class CrewScreen extends StatefulWidget {
  final UserProfile profile;
  const CrewScreen({super.key, required this.profile});

  @override
  State<CrewScreen> createState() => _CrewScreenState();
}

class _CrewScreenState extends State<CrewScreen> {
  late String _selected = widget.profile.avatar;
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final user = await ApiService.instance.setAvatar(_selected);
      if (!mounted) return;
      Navigator.of(context).pop(user);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final picked = Crew.byKey(_selected);
    final changed = _selected != widget.profile.avatar;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('The Coda Crew')),
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: Crew.all.length,
                  itemBuilder: (context, i) {
                    final m = Crew.all[i];
                    final sel = m.key == _selected;
                    return EnterAnimation(
                      delayMs: 40 * i,
                      child: GestureDetector(
                        onTap: () => setState(() => _selected = m.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                m.color.withValues(alpha: sel ? 0.4 : 0.14),
                                Colors.white.withValues(alpha: 0.03),
                              ],
                            ),
                            border: Border.all(
                              color: sel ? m.color : YC.glassBorder,
                              width: sel ? 3 : 1,
                            ),
                            boxShadow: sel
                                ? [
                                    BoxShadow(
                                      color: m.color.withValues(alpha: 0.45),
                                      blurRadius: 20,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: LayoutBuilder(
                                        builder: (context, c) => CharacterView(
                                          member: m,
                                          size: c.biggest.shortestSide,
                                          mood: sel ? Mood.happy : Mood.idle,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      m.name,
                                      style: YC.display(
                                        18,
                                        color: sel ? Colors.white : YC.text,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      m.tagline,
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      style: const TextStyle(
                                        color: YC.muted,
                                        fontSize: 12,
                                        height: 1.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (m.key == widget.profile.avatar)
                                const Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Pill('YOU', colors: YC.aquaGradient),
                                ),
                              if (sel)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: CircleAvatar(
                                    radius: 13,
                                    backgroundColor: m.color,
                                    child: const Icon(
                                      Icons.check_rounded,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: ToyButton(
                  colors: YC.playGradient,
                  shimmer: changed,
                  onPressed: changed && !_saving ? _save : null,
                  child: Text(
                    changed
                        ? 'PLAY AS ${picked.name.toUpperCase()}'
                        : '${picked.name} is your character',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
