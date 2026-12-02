import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/photo_model.dart';
class PhotoPresenter extends ChangeNotifier {
  
  static final PhotoPresenter instance = PhotoPresenter();

  PhotoPresenter({
    FirebaseStorage? storage,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _storage = storage ?? FirebaseStorage.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseStorage _storage;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final ImagePicker _picker = ImagePicker();

  final List<Photo> _photos = [];

  bool isLoading = false;
  bool isUploading = false;
  double uploadProgress = 0;
  String? errorMessage;

  bool _loaded = false;

  CollectionReference<Map<String, dynamic>> _photosCollection(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('progress_photos');
  }

  Future<XFile?> pickImage() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
  }

  Future<void> loadPhotos({bool force = false}) async {
    if (isLoading || (_loaded && !force)) return;

    final user = _auth.currentUser;
    if (user == null) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _photosCollection(user.uid).get();

      _photos
        ..clear()
        ..addAll(snapshot.docs.map((doc) => Photo.fromMap(doc.data())));

      _loaded = true;
    } on FirebaseException catch (e) {
      errorMessage = 'Could not load photos: ${e.message ?? e.code}';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<Photo?> uploadPhoto(
    XFile image,
    DateTime dateTaken, {
    String? workoutId,
  }) async {
    if (isUploading) return null;

    final user = _auth.currentUser;
    if (user == null) {
      errorMessage = 'You need to be logged in to upload photos.';
      notifyListeners();
      return null;
    }

    isUploading = true;
    uploadProgress = 0;
    errorMessage = null;
    notifyListeners();

    StreamSubscription<TaskSnapshot>? progressSub;

    try {
      final id = const Uuid().v4();
      final extension = _extensionFor(image);
      final storagePath = 'users/${user.uid}/progress_photos/$id.$extension';
      final ref = _storage.ref(storagePath);
      final bytes = await image.readAsBytes();
      final task = ref.putData(
        bytes,
        SettableMetadata(contentType: _contentTypeFor(extension)),
      );

      progressSub = task.snapshotEvents.listen((snapshot) {
        if (snapshot.totalBytes > 0) {
          uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
          notifyListeners();
        }
      });

      await task;
      final url = await ref.getDownloadURL();

      final photo = Photo(
        id: id,
        url: url,
        storagePath: storagePath,
        workoutId: workoutId,
        dateTaken: dateTaken,
        dateUploaded: DateTime.now(),
      );

      await _photosCollection(user.uid).doc(id).set(photo.toMap());

      _photos.add(photo);
      return photo;
    } on FirebaseException catch (e) {
      errorMessage = 'Upload failed: ${e.message ?? e.code}';
      return null;
    } catch (e) {
      errorMessage = 'Upload failed: $e';
      return null;
    } finally {
      await progressSub?.cancel();
      isUploading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(Photo photo) async {
    photo.isFavorite = !photo.isFavorite;
    notifyListeners();

    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _photosCollection(user.uid)
          .doc(photo.id)
          .update({'isFavorite': photo.isFavorite});
    } on FirebaseException catch (e) {
      // Undo the change if it didn't save
      photo.isFavorite = !photo.isFavorite;
      errorMessage = 'Could not update favorite: ${e.message ?? e.code}';
      notifyListeners();
    }
  }

  List<Photo> getAllPhotos() {
    return List.unmodifiable(_photos);
  }

  // Get photos sorted newest first
  List<Photo> getPhotosNewestFirst() {
    final photos = List<Photo>.from(_photos);

    photos.sort(
      (a, b) => b.dateTaken.compareTo(a.dateTaken),
    );

    return photos;
  }

  List<Photo> getPhotosForWorkout(String workoutId) {
    return getPhotosNewestFirst()
        .where((photo) => photo.workoutId == workoutId)
        .toList();
  }

  Photo? getPhotoById(String id) {
    for (final photo in _photos) {
      if (photo.id == id) {
        return photo;
      }
    }

    return null;
  }

  String _extensionFor(XFile image) {
    final name = image.name.isNotEmpty ? image.name : image.path;
    final dot = name.lastIndexOf('.');
    if (dot == -1 || dot == name.length - 1) return 'jpg';
    return name.substring(dot + 1).toLowerCase();
  }

  String _contentTypeFor(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      default:
        return 'image/jpeg';
    }
  }
}
