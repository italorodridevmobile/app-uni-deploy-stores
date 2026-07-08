class NotificationModel {
  final int id;
  final DateTime date;
  final String title;
  final String message;
  final String type;
  final String image;
  final List<String> segments;

  NotificationModel({
    required this.id,
    required this.date,
    required this.title,
    required this.message,
    required this.type,
    required this.image,
    required this.segments,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      date: DateTime.parse(json['date']),
      title: json['title'],
      message: json['message'],
      type: json['type'],
      image: json['image'] ?? '',
      segments: List<String>.from(json['segments'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'title': title,
      'message': message,
      'type': type,
      'image': image,
      'segments': segments,
    };
  }
}
