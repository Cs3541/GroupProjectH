import 'package:flutter/material.dart';
import '../presenters/photo_presenter.dart';
import '../presenters/workout_presenter.dart';

class PhotoGalleryScreen extends StatefulWidget {
  final PhotoPresenter presenter;

  const PhotoGalleryScreen({
    super.key,
    required this.presenter,
  });

  @override
  State<PhotoGalleryScreen> createState() =>
      _PhotoGalleryScreenState();
}

class _PhotoGalleryScreenState
    extends State<PhotoGalleryScreen> {

  @override
  void initState() {
    super.initState();
    widget.presenter.loadPhotos();
  }

  String? _workoutName(String? workoutId) {
    if (workoutId == null) return null;
    for (final workout in WorkoutPresenter.instance.workouts) {
      if (workout.id == workoutId) return workout.name;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Photos'),
      ),

      body: ListenableBuilder(
        listenable: widget.presenter,
        builder: (context, _) {
          final presenter = widget.presenter;
          final photos = presenter.getPhotosNewestFirst();

          if (presenter.isLoading && photos.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (photos.isEmpty) {
            return Center(
              child: Text(
                presenter.errorMessage ?? 'No progress photos yet.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => presenter.loadPhotos(force: true),
            child: ListView.builder(
              itemCount: photos.length,

              itemBuilder: (context, index) {
                final photo = photos[index];

                return Column(
                  children: [
                    const SizedBox(height: 16),

                    if (photo.url == null)
                      const Text('Could not load photo')
                    else
                      Image.network(
                        photo.url!,
                        width: 250,
                        height: 250,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const SizedBox(
                            width: 250,
                            height: 250,
                            child: Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return const Text('Could not load photo');
                        },
                      ),

                    const SizedBox(height: 8),

                    Text(
                      '${photo.dateTaken.month}/${photo.dateTaken.day}/${photo.dateTaken.year}',
                    ),

                    if (_workoutName(photo.workoutId) != null)
                      Text(
                        'Workout: ${_workoutName(photo.workoutId)}',
                        style: const TextStyle(fontSize: 12),
                      ),

                    IconButton(
                      icon: Icon(
                        photo.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,

                        color: photo.isFavorite
                            ? Colors.red
                            : Colors.grey,
                      ),

                      onPressed: () {
                        presenter.toggleFavorite(photo);
                      },
                    ),

                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
