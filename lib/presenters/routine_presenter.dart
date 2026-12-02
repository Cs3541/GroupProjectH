import 'package:flutter/foundation.dart';
import '../models/routine_exercise_model.dart';
import '../models/routine_model.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RoutinePresenter {
  static final List<Routine> _routines = [];
  static final _RoutineChanges _changes = _RoutineChanges();
  static Listenable get changes => _changes;

  // users/{uid}/routines/{routineId}
  static CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(FirebaseAuth.instance.currentUser!.uid)
          .collection('routines');

  // Loads the current user's routines from Firestore into the local cache.
  static Future<void> loadRoutines() async {
    final snapshot = await _collection.get();
    _routines
      ..clear()
      ..addAll(snapshot.docs.map((doc) => Routine.fromMap(doc.data())));
  }

  static void _save(Routine routine) {
    _collection.doc(routine.id).set(routine.toMap());
  }

  List<Routine> getAllRoutines() {
    return List.unmodifiable(_routines);
  }

  Routine addRoutine(String name) {
    var id = name.trim().toLowerCase();

    final routine = Routine(id: id, name: name.trim(), exercises: []);
    _routines.add(routine);
    _save(routine);
    _changes.changed();
    return routine;
  }

  void deleteRoutine(String id) {
    _routines.removeWhere((routine) => routine.id == id);
    _collection.doc(id).delete();
    _changes.changed();
  }

  RoutineExercise? addExerciseToRoutine(
    String routineId,
    String exerciseId, {
    int? goalSets,
    int? goalReps,
    int? goalWeight,
    double? goalDuration,
    int? goalDistance,
  }) {
    final routine = getRoutineById(routineId);
    if (routine == null) return null;

    const uuid = Uuid();
  
    final routineExercise = RoutineExercise(
      id: uuid.v4(),
      exerciseId: exerciseId,
      goalSets: goalSets,
      goalReps: goalReps,
      goalWeight: goalWeight,
      goalDuration: goalDuration,
      goalDistance: goalDistance,
    );
    routine.exercises.add(routineExercise);
    _save(routine);
    _changes.changed();
    return routineExercise;
  }

  void setRoutineDays(String routineId, Set<int> days) {
    final routine = getRoutineById(routineId);
    if (routine == null) return;
    routine.days.clear();
    routine.days.addAll(days);
    _save(routine);
    _changes.changed();
  }

  List<Routine> getRoutinesForDay(int weekday) {
    List<Routine> matchingRoutines = [];

    for (Routine routine in _routines) {
      if (routine.days.contains(weekday)) {
        matchingRoutines.add(routine);
      }
    }
    return matchingRoutines;
  }

  Routine? getRoutineById(String id) {
    for (final routine in _routines) {
      if (routine.id == id) {
        return routine;
      }
    }

    return null;
  }
}

class _RoutineChanges extends ChangeNotifier {
  void changed() => notifyListeners();
}
