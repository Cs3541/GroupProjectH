import 'package:flutter/material.dart';
import '../presenters/exercise_presenter.dart';

class ExerciseListScreen extends StatefulWidget {
  final bool isSelecting; // true when opened to pick an exercise

  const ExerciseListScreen({super.key, this.isSelecting = false});

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  final ExercisePresenter _exercisePresenter = ExercisePresenter();

  static const List<String> _categories = [
    'Strength',
    'Cardio',
    'Core',
    'Flexibility',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final exercises = _exercisePresenter.getAllExercises();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isSelecting ? 'Choose an Exercise' : 'Exercise List'),
      ),
      body: ListView.builder(
        // One extra item at the end for the add button.
        itemCount: exercises.length + 1,
        itemBuilder: (context, index) {
          if (index == exercises.length) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                onPressed: _showAddExerciseDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add Exercise'),
              ),
            );
          }

          final exercise = exercises[index];
          return ListTile(
            leading: const Icon(Icons.fitness_center),
            title: Text(exercise.name),
            subtitle: Text(exercise.category),
            onTap: widget.isSelecting
                ? () => Navigator.pop(context, exercise) // send it back
                : null,
          );
        },
      ),
    );
  }

  Future<void> _showAddExerciseDialog() async {
    var name = '';
    var category = _categories.first;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('New Exercise'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    autofocus: true,
                    decoration: const InputDecoration(labelText: 'Exercise name'),
                    onChanged: (value) => name = value,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setDialogState(() => category = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || name.trim().isEmpty || !mounted) return;

    final added = _exercisePresenter.addExercise(name, category);
    if (added == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"${name.trim()}" already exists.')),
      );
      return;
    }

    setState(() {});
  }
}
