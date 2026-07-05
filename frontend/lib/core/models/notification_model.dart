class NotificationModel {
  final String id;
  final String message;
  final String statut; // 'read' ou 'unread'
  final DateTime date;
  final String userId;

  NotificationModel({
    required this.id,
    required this.message,
    required this.statut,
    required this.date,
    required this.userId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String,
      message: json['message'] as String,
      statut: json['statut'] as String? ?? 'unread',
      date: DateTime.parse(json['date'] as String),
      userId: json['userId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': message,
      'statut': statut,
      'date': date.toIso8601String(),
      'userId': userId,
    };
  }

  bool get isRead => statut == 'read';
}
