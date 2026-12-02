import 'package:flutter/material.dart';

import '../presenters/achievement_presenter.dart';
import '../presenters/photo_presenter.dart';
import '../presenters/workout_presenter.dart';
import '../utils/format.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final presenter = AchievementPresenter();

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          WorkoutPresenter.instance,
          PhotoPresenter.instance,
        ]),
        builder: (context, _) {
          final badges = presenter.badges();
          final records = presenter.personalRecords();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [

              LevelCard(presenter: presenter),

              const SizedBox(height: 24),

              Text(
                'Badges (${presenter.earnedBadgeCount}/${badges.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              for (final badge in badges)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: badge.earned
                          ? Colors.amber
                          : Colors.grey.shade300,
                      child: Icon(
                        badge.icon,
                        color: badge.earned ? Colors.white : Colors.grey,
                      ),
                    ),
                    title: Text(
                      badge.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: badge.earned ? null : Colors.grey.shade600,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(badge.description),
                        if (!badge.earned) ...[
                          const SizedBox(height: 6),
                          LinearProgressIndicator(value: badge.progress),
                          const SizedBox(height: 2),
                          Text(
                            '${badge.current} / ${badge.goal}',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                    trailing: badge.earned
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                  ),
                ),

              const SizedBox(height: 24),

              const Text(
                'Personal Records',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              if (records.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.emoji_events),
                    title: Text('No records yet'),
                    subtitle: Text('Finish a workout to set your first PR.'),
                  ),
                )
              else
                for (final record in records)
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.emoji_events,
                        color: Colors.amber,
                      ),
                      title: Text(record.exerciseName),
                      subtitle: Text('Set on ${shortDate(record.date)}'),
                      trailing: Text(
                        '${compactNumber(record.weight)} × ${record.reps}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  final AchievementPresenter presenter;

  const LevelCard({super.key, required this.presenter});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                '${presenter.level}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level ${presenter.level}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: presenter.levelProgress),
                  const SizedBox(height: 4),
                  Text(
                    '${presenter.xpIntoLevel} / ${AchievementPresenter.xpPerLevel} XP to next level',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}