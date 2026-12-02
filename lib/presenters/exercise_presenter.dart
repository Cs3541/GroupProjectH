
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/exercise_model.dart';

class ExercisePresenter {
  static final List<Exercise> _exercises = [];

  static final List<Exercise> _defaultExercises = [
    Exercise(
      id: 'bench_press',
      name: 'Bench Press',
      category: 'Strength',
    ),
    Exercise(
      id: 'squat',
      name: 'Squat',
      category: 'Strength',
    ),
    Exercise(
      id: 'running',
      name: 'Running',
      category: 'Cardio',
    ),
    Exercise(
      id: 'plank',
      name: 'Plank',
      category: 'Core',
    ),
  ];

  static CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('exercises');

  static Future<void> loadExercises() async {
    final snapshot = await _collection.get();

    if (snapshot.docs.isEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final exercise in _defaultExercises) {
        batch.set(_collection.doc(exercise.id), exercise.toMap());
      }
      await batch.commit();
      _exercises
        ..clear()
        ..addAll(_defaultExercises);
      return;
    }

    _exercises
      ..clear()
      ..addAll(snapshot.docs.map((doc) => Exercise.fromMap(doc.data())));
  }

  List<Exercise> getAllExercises() {
    return List.unmodifiable(_exercises);
  }

  Exercise? addExercise(String name, String category) {
    final id = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
    if (getExerciseById(id) != null) return null;

    final exercise = Exercise(id: id, name: name.trim(), category: category);
    _exercises.add(exercise);
    _collection.doc(exercise.id).set(exercise.toMap());
    return exercise;
  }

  Exercise? getExerciseById(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) {
        return exercise;
      }
    }

    return null;
  }
}
