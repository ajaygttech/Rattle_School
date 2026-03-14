class Course {
  const Course({
    required this.id,
    required this.heading,
    required this.title,
    required this.category,
    required this.level,
    required this.duration,
    required this.price,
    required this.coverImage,
    required this.description,
  });

  final int id;
  final String heading;
  final String title;
  final String category;
  final String level;
  final String duration;
  final int price;
  final String coverImage;
  final String description;

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: (json['id'] as num?)?.toInt() ?? 0,
      heading: json['heading'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? '',
      level: json['level'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      coverImage: json['cover_image'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.name,
    required this.description,
    required this.duration,
    required this.videoUrl,
    required this.audioUrl,
    required this.thumbnailUrl,
  });

  final int id;
  final String name;
  final String description;
  final String duration;
  final String videoUrl;
  final String audioUrl;
  final String thumbnailUrl;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      duration: json['duration'] as String? ?? '',
      videoUrl: json['video_url'] as String? ?? '',
      audioUrl: json['audio_url'] as String? ?? '',
      thumbnailUrl: json['thumbnail_url'] as String? ?? '',
    );
  }
}
