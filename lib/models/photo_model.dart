class Photo {
  
  final String id;
  final String path;
  final String? url;
  final String? storagePath;
  final String? workoutId;
  final DateTime dateTaken;
  final DateTime dateUploaded;
  bool isFavorite;

  Photo({
    required this.id,
    this.path = '',
    this.url,
    this.storagePath,
    this.workoutId,
    required this.dateTaken,
    required this.dateUploaded,
    this.isFavorite = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'storagePath': storagePath,
      'workoutId': workoutId,
      'dateTaken': dateTaken.toIso8601String(),
      'dateUploaded': dateUploaded.toIso8601String(),
      'isFavorite': isFavorite,
    };
  }

  factory Photo.fromMap(Map<String, dynamic> map) {
    return Photo(
      id: map['id'] as String,
      path: (map['path'] as String?) ?? '',
      url: map['url'] as String?,
      storagePath: map['storagePath'] as String?,
      workoutId: map['workoutId'] as String?,
      dateTaken: DateTime.parse(map['dateTaken'] as String),
      dateUploaded: DateTime.parse(map['dateUploaded'] as String),
      isFavorite: (map['isFavorite'] as bool?) ?? false,
    );
  }
}