class Course {
  const Course({
    required this.id,
    required this.heading,
    required this.title,
    required this.creatorName,
    required this.isFeatured,
    required this.category,
    required this.level,
    required this.courseType,
    required this.duration,
    required this.price,
    required this.coverImage,
    required this.description,
    required this.details,
  });

  final int id;
  final String heading;
  final String title;
  final String creatorName;
  final bool isFeatured;
  final String category;
  final String level;
  final String courseType;
  final String duration;
  final int price;
  final String coverImage;
  final String description;
  final String details;

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: (json['id'] as num?)?.toInt() ?? 0,
      heading: json['heading'] as String? ?? '',
      title: json['title'] as String? ?? '',
      creatorName: json['creator_name'] as String? ?? '',
      isFeatured: json['is_featured'] as bool? ?? false,
      category: json['category'] as String? ?? '',
      level: json['level'] as String? ?? '',
      courseType: json['course_type'] as String? ?? 'video',
      duration: json['duration'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      coverImage: json['cover_image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      details: json['details'] as String? ?? '',
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.mediaType,
    required this.mediaUrl,
    required this.videoUrl,
    required this.audioUrl,
    required this.thumbnailUrl,
    required this.streamKind,
  });

  final int id;
  final String name;
  final String description;
  final String duration;
  final String mediaType;
  final String mediaUrl;
  final String videoUrl;
  final String audioUrl;
  final String thumbnailUrl;
  final String streamKind;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      mediaType: json['media_type'] as String? ?? 'video',
      mediaUrl: json['media_url'] as String? ?? '',
      videoUrl: json['video_url'] as String? ?? '',
      audioUrl: json['audio_url'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
      streamKind: json['stream_kind'] as String? ?? 'file',
    );
  }
}
