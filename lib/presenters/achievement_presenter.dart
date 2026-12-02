import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import 'photo_presenter.dart';
import 'workout_presenter.dart';

class PersonalRecord {
  final String exerciseName;
  final double weight;
  final int reps;
  final DateTime date;

  const PersonalRecord({
    required this.exerciseName,
    required this.weight,
    required this.reps,
    required this.date,
  });
}

class AchievementBadge {
  final String name;
  final String description;
  final IconData icon;
  final int current;
  final int goal;

  const AchievementBadge({
    required this.name,
    required this.description,
    required this.icon,
    required this.current,
    required this.goal,
  });

  bool get earned => current >= goal;

  double get progress => goal == 0 ? 1 : (current / goal).clamp(0, 1).toDouble();
}

class AchievementPresenter {
  static const int xpPerWorkout = 50;
  static const int xpPerSet = 5;
  static const int xpPerLevel = 200;

  List<Workout> get _workouts => WorkoutPresenter.instance.workouts;

  List<PersonalRecord> personalRecords() {
    final best = <String, PersonalRecord>{};

    for (final workout in _workouts) {
      for (final exercise in workout.exercises) {
        for (final set in exercise.sets) {
          final current = best[exercise.name];
          final isBetter = current == null ||
              set.weight > current.weight ||
              (set.weight == current.weight && set.reps > current.reps);

          if (isBetter) {
            best[exercise.name] = PersonalRecord(
              exerciseName: exercise.name,
              weight: set.weight,
              reps: set.reps,
              date: workout.date,
            );
          }
        }
      }
    }

    final records = best.values.toList()
      ..sort((a, b) => b.weight.compareTo(a.weight));
    return records;
  }

  int get totalSets => _workouts.fold(
        0,
        (sum, w) => sum + w.exercises.fold(0, (s, e) => s + e.sets.length),
      );

  int get xp => _workouts.length * xpPerWorkout + totalSets * xpPerSet;
  int get level => xp ~/ xpPerLevel + 1;
  int get xpIntoLevel => xp % xpPerLevel;
  double get levelProgress => xpIntoLevel / xpPerLevel;

  List<AchievementBadge> badges() {
    final workouts = _workouts;

    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final thisWeek = workouts.where((w) => w.date.isAfter(cutoff)).length;

    final totalVolume =
        workouts.fold<double>(0, (sum, w) => sum + w.totalVolume);

    final exerciseNames = <String>{
      for (final w in workouts)
        for (final e in w.exercises) e.name,
    };

    final photoCount = PhotoPresenter.instance.getAllPhotos().length;

    return [
      AchievementBadge(
        name: 'First Step',
        description: 'Log your first workout',
        icon: Icons.flag,
        current: workouts.length,
        goal: 1,
      ),
      AchievementBadge(
        name: 'Getting Started',
        description: 'Log 5 workouts',
        icon: Icons.directions_run,
        current: workouts.length,
        goal: 5,
      ),
      AchievementBadge(
        name: 'Dedicated',
        description: 'Log 10 workouts',
        icon: Icons.local_fire_department,
        current: workouts.length,
        goal: 10,
      ),
      AchievementBadge(
        name: 'Week Warrior',
        description: 'Log 3 workouts in 7 days',
        icon: Icons.calendar_month,
        current: thisWeek,
        goal: 3,
      ),
      AchievementBadge(
        name: 'Well Rounded',
        description: 'Train 3 different exercises',
        icon: Icons.category,
        current: exerciseNames.length,
        goal: 3,
      ),
      AchievementBadge(
        name: 'Heavy Lifter',
        description: 'Move 10,000 total volume',
        icon: Icons.fitness_center,
        current: totalVolume.round(),
        goal: 10000,
      ),
      AchievementBadge(
        name: 'Picture Perfect',
        description: 'Upload a progress photo',
        icon: Icons.photo_camera,
        current: photoCount,
        goal: 1,
      ),
    ];
  }

  int get earnedBadgeCount => badges().where((b) => b.earned).length;
}