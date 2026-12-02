class EventModel {
  const EventModel({
    this.id,
    required this.name,
    required this.eventType,
    required this.location,
    required this.date,
    this.durationSeconds = 8,
    this.speedPreset = 'Normal',
    this.overlayPath,
    this.musicPath,
    this.coverImagePath,
    this.finalImagePath,
    this.createdBy,
  });

  final int? id;
  final String name;
  final String eventType;
  final String location;
  final DateTime date;
  final int durationSeconds;
  final String speedPreset;
  final String? overlayPath;
  final String? musicPath;
  final String? coverImagePath;
  final String? finalImagePath;
  final int? createdBy;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'event_type': eventType,
    'location': location,
    'date_iso': date.toIso8601String(),
    'duration_seconds': durationSeconds,
    'speed_preset': speedPreset,
    'overlay_path': overlayPath,
    'music_path': musicPath,
    'cover_image_path': coverImagePath,
    'final_image_path': finalImagePath,
    'created_by': createdBy,
    'created_at': DateTime.now().toIso8601String(),
  };

  factory EventModel.fromMap(Map<String, Object?> map) => EventModel(
    id: map['id'] as int,
    name: map['name'] as String,
    eventType: map['event_type'] as String,
    location: map['location'] as String,
    date: DateTime.parse(map['date_iso'] as String),
    durationSeconds: map['duration_seconds'] as int? ?? 8,
    speedPreset: map['speed_preset'] == 'Lento' ? 'Lento' : 'Normal',
    overlayPath: map['overlay_path'] as String?,
    musicPath: map['music_path'] as String?,
    coverImagePath: map['cover_image_path'] as String?,
    finalImagePath: map['final_image_path'] as String?,
    createdBy: map['created_by'] as int?,
  );
}
