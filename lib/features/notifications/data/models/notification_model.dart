class NotificationModel {
  final String id;
  final String title;
  final String body;
  final String time;
  final bool unread;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.unread = true,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      time: json['time'] as String,
      unread: json['unread'] as bool? ?? true,
    );
  }
}
