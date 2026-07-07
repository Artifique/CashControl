import '../utils/json_helpers.dart';

class NotificationModel {
  final String id;
  final String message;
  final String statut;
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
      id: JsonHelpers.reqString(json, 'id', 'id'),
      message: JsonHelpers.reqString(json, 'message', 'message'),
      statut: JsonHelpers.optString(json, 'statut', 'statut') ?? 'unread',
      date: JsonHelpers.reqDateTime(json, 'date', 'date'),
      userId: JsonHelpers.reqString(json, 'userId', 'user_id'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'statut': statut,
      'date': date.toIso8601String(),
      'userId': userId,
    };
  }

  bool get isRead => statut == 'read';
}
