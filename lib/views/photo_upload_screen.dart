import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../presenters/photo_presenter.dart';
import 'photo_gallery_screen.dart';

class PhotoUploadScreen extends StatefulWidget {
  final PhotoPresenter presenter;
  final String? workoutId;
  final String? workoutName;
  final DateTime? workoutDate;

  const PhotoUploadScreen({
    super.key,
    required this.presenter,
    this.workoutId,
    this.workoutName,
    this.workoutDate,
  });

  @override
  State<PhotoUploadScreen> createState() =>
      _PhotoUploadScreenState();
}

class _PhotoUploadScreenState
    extends State<PhotoUploadScreen> {

  late DateTime selectedDate = widget.workoutDate ?? DateTime.now();

  XFile? selectedImage;
  Uint8List? selectedBytes;

  Future<void> selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  Future<void> selectPhoto() async {
    final image = await widget.presenter.pickImage();
    if (image == null) return;

    final bytes = await image.readAsBytes();

    if (!mounted) return;

    setState(() {
      selectedImage = image;
      selectedBytes = bytes;
    });
  }

  Future<void> uploadPhoto() async {
    final image = selectedImage;
    if (image == null) return;

    final photo = await widget.presenter.uploadPhoto(
      image,
      selectedDate,
      workoutId: widget.workoutId,
    );

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    if (photo == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.presenter.errorMessage ?? 'Upload failed',
          ),
        ),
      );
      return;
    }

    messenger.showSnackBar(
      const SnackBar(content: Text('Photo uploaded!')),
    );

    setState(() {
      selectedImage = null;
      selectedBytes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.workoutId == null
              ? 'Upload Progress Photo'
              : 'Add Workout Photo',
        ),
      ),

      body: ListenableBuilder(
        listenable: widget.presenter,
        builder: (context, _) {
          final uploading = widget.presenter.isUploading;

          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  if (widget.workoutName != null) ...[
                    Text(
                      'Attaching to: ${widget.workoutName}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const Text(
                    'When was this photo taken?',
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}',
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: uploading ? null : selectDate,
                    child: const Text('Choose Date'),
                  ),

                  ElevatedButton(
                    onPressed: uploading ? null : selectPhoto,
                    child: const Text('Select Photo'),
                  ),

                  const SizedBox(height: 12),

                  ElevatedButton(
                    onPressed: uploading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PhotoGalleryScreen(
                                  presenter: widget.presenter,
                                ),
                              ),
                            );
                          },
                    child: const Text('View Photo Gallery'),
                  ),

                  const SizedBox(height: 20),

                  if (selectedBytes != null) ...[
                    Image.memory(
                      selectedBytes!,
                      width: 250,
                      height: 250,
                      fit: BoxFit.cover,
                    ),

                    const SizedBox(height: 16),

                    if (uploading) ...[
                      SizedBox(
                        width: 250,
                        child: LinearProgressIndicator(
                          value: widget.presenter.uploadProgress > 0
                              ? widget.presenter.uploadProgress
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Uploading... '
                        '${(widget.presenter.uploadProgress * 100).round()}%',
                      ),
                    ] else
                      ElevatedButton.icon(
                        onPressed: uploadPhoto,
                        icon: const Icon(Icons.cloud_upload),
                        label: const Text('Upload Photo'),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
