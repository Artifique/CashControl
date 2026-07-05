import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';

class NotificationService {
  final SupabaseClient _client = Supabase.instance.client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<NotificationModel>> getAll() async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('notifications')
          .select()
          .eq('userId', uid)
          .order('date', ascending: false);
      return data
          .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<NotificationModel>> getUnread() async {
    final uid = _userId;
    if (uid == null) return [];
    try {
      final List<dynamic> data = await _client
          .from('notifications')
          .select()
          .eq('userId', uid)
          .eq('statut', 'unread')
          .order('date', ascending: false);
      return data
          .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<int> getUnreadCount() async {
    final unread = await getUnread();
    return unread.length;
  }

  Future<void> markAsRead(String id) async {
    await _client
        .from('notifications')
        .update({'statut': 'read'})
        .eq('id', id);
  }

  Future<void> markAllAsRead() async {
    final uid = _userId;
    if (uid == null) return;
    await _client
        .from('notifications')
        .update({'statut': 'read'})
        .eq('userId', uid)
        .eq('statut', 'unread');
  }

  Future<void> create({
    required String message,
  }) async {
    final uid = _userId;
    if (uid == null) return;
    await _client.from('notifications').insert({
      'message': message,
      'statut': 'unread',
      'date': DateTime.now().toIso8601String(),
      'userId': uid,
    });
  }

  Future<void> delete(String id) async {
    await _client.from('notifications').delete().eq('id', id);
  }
}
