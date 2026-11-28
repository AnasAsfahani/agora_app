import 'data.dart';

class NotificationModel {
  int? id;
  int? userId;
  String? type;
  String? title;
  String? body;
  bool? isRead;
  DateTime? createdAt;
  Data? data;

  NotificationModel({
    this.id,
    this.userId,
    this.type,
    this.title,
    this.body,
    this.isRead,
    this.createdAt,
    this.data,
  });
  factory NotificationModel.empty() {
    return NotificationModel(
                                body: 'longlonglonglonglonglonglong',
                                title: 'longlong',
                                createdAt: DateTime.now(),
                              );
  }
  @override
  String toString() {
    return 'Notification(id: $id, userId: $userId, type: $type, title: $title, body: $body, isRead: $isRead, createdAt: $createdAt, data: $data)';
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        id: json['id'] as int?,
        userId: json['userId'] as int?,
        type: json['type'] as String?,
        title: json['title'] as String?,
        body: json['body'] as String?,
        isRead: json['isRead'] as bool?,
        createdAt:
            json['createdAt'] == null
                ? null
                : DateTime.parse(json['createdAt'] as String),
        data:
            json['data'] == null
                ? null
                : Data.fromJson(json['data'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'type': type,
    'title': title,
    'body': body,
    'isRead': isRead,
    'createdAt': createdAt?.toIso8601String(),
  };
}
