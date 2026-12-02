import 'package:flutter/material.dart';
import '../models/photo_model.dart';
import '../models/workout_model.dart';
import '../presenters/photo_presenter.dart';
import '../utils/format.dart';
import '../utils/workout_format.dart';
import 'photo_upload_screen.dart';

// Shows one completed workout: its exercises/sets and any attached photos
class WorkoutDetailScreen extends StatefulWidget {
  final Workout workout;

  const WorkoutDetailScreen({super.key, required this.workout});

  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  final PhotoPresenter _photos = PhotoPresenter.instance;

  @override
  void initState() {
    super.initState();
    _photos.loadPhotos();
  }

  void _addPhoto() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PhotoUploadScreen(
          presenter: _photos,
          workoutId: widget.workout.id,
          workoutName: widget.workout.name,
          workoutDate: widget.workout.date,
        ),
      ),
    );
  }

  void _openPhoto(Photo photo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(
              '${photo.dateTaken.month}/${photo.dateTaken.day}/${photo.dateTaken.year}',
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              child: Image.network(photo.url!),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workout = widget.workout;

    return Scaffold(
      appBar: AppBar(title: Text(workout.name)),

      body: ListenableBuilder(
        listenable: _photos,
        builder: (context, _) {
          final photos = _photos.getPhotosForWorkout(workout.id);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [

              // Summary
              Text(
                '${shortDate(workout.date)}'
                '${workout.duration.inSeconds > 0 ? ' • ${formatDuration(workout.duration)}' : ''}'
                ' • volume ${compactNumber(workout.totalVolume)}',
                style: const TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 16),

              // Photos
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Photos',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _addPhoto,
                    icon: const Icon(Icons.add_a_photo),
                    label: const Text('Add photo'),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              if (_photos.isLoading && photos.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (photos.isEmpty)
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.photo_outlined),
                    title: Text('No photos for this workout yet.'),
                  ),
                )
              else
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final photo = photos[index];
                      if (photo.url == null) return const SizedBox.shrink();

                      return GestureDetector(
                        onTap: () => _openPhoto(photo),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            photo.url!,
                            width: 140,
                            height: 140,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              width: 140,
                              height: 140,
                              child: Center(child: Icon(Icons.broken_image)),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 24),

              // Exercises
              const Text(
                'Exercises',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              for (final exercise in workout.exercises)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        for (var i = 0; i < exercise.sets.length; i++)
                          Text(
                            'Set ${i + 1}: ${exercise.sets[i].reps} reps × '
                            '${compactNumber(exercise.sets[i].weight)}',
                          ),
                      ],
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
