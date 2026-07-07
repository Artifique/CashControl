import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_model.dart';
import 'supabase_crud_mixin.dart';

class NotificationService with SupabaseCrudMixin {
  static const _table = 'notifications';

  Future<List<NotificationModel>> getAll() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select()
          .eq('userId', uid)
          .order('date', ascending: false);
      return data
          .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des notifications');
  }

  Future<NotificationModel?> getById(String id) async {
    final uid = requireUserId();
    return runQuery(() async {
      final data = await client
          .from(_table)
          .select()
          .eq('id', id)
          .eq('userId', uid)
          .maybeSingle();
      if (data == null) return null;
      return NotificationModel.fromJson(data);
    }, 'Chargement de la notification');
  }

  Future<List<NotificationModel>> getUnread() async {
    final uid = requireUserId();
    return runQuery(() async {
      final List<dynamic> data = await client
          .from(_table)
          .select()
          .eq('userId', uid)
          .eq('statut', 'unread')
          .order('date', ascending: false);
      return data
          .map((json) => NotificationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }, 'Chargement des notifications non lues');
  }

  Future<int> getUnreadCount() async {
    final unread = await getUnread();
    return unread.length;
  }

  Future<NotificationModel> markAsRead(String id) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client
          .from(_table)
          .update({'statut': 'read'})
          .eq('id', id)
          .eq('userId', uid)
          .select()
          .single();
      return NotificationModel.fromJson(response);
    }, 'Marquage de la notification');
  }

  Future<void> markAllAsRead() async {
    final uid = requireUserId();
    await runQuery(() async {
      await client
          .from(_table)
          .update({'statut': 'read'})
          .eq('userId', uid)
          .eq('statut', 'unread');
    }, 'Marquage de toutes les notifications');
  }

  Future<NotificationModel> create({required String message}) async {
    final uid = requireUserId();
    return runQuery(() async {
      final response = await client.from(_table).insert({
        'message': message,
        'statut': 'unread',
        'date': DateTime.now().toIso8601String(),
        'userId': uid,
      }).select().single();
      return NotificationModel.fromJson(response);
    }, 'Création de la notification');
  }

  Future<void> delete(String id) async {
    final uid = requireUserId();
    await runQuery(() async {
      await client.from(_table).delete().eq('id', id).eq('userId', uid);
    }, 'Suppression de la notification');
  }
}
