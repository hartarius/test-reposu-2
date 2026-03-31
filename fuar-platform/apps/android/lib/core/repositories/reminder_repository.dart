import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

/// Hatırlatıcı işlemleri repository
class ReminderRepository {
  final SupabaseClient _client;
  
  ReminderRepository(this._client);
  
  /// Kullanıcının tüm hatırlatıcılarını getir
  Future<List<Reminder>> getReminders({bool includesSent = false}) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];
    
    var query = _client
        .from('reminders')
        .select()
        .eq('user_id', userId);
    
    if (!includesSent) {
      query = query.eq('is_sent', false);
    }
    
    final response = await query.order('remind_at');
    
    return (response as List)
        .map((json) => Reminder.fromJson(_mapReminderJson(json)))
        .toList();
  }
  
  /// Fuar için hatırlatıcı oluştur
  Future<Reminder> createReminder({
    required int fairId,
    required DateTime remindAt,
    String reminderType = 'push',
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    final response = await _client
        .from('reminders')
        .insert({
          'user_id': userId,
          'fair_id': fairId,
          'remind_at': remindAt.toIso8601String(),
          'reminder_type': reminderType,
        })
        .select()
        .single();
    
    return Reminder.fromJson(_mapReminderJson(response));
  }
  
  /// Hatırlatıcı sil
  Future<void> deleteReminder(int reminderId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw Exception('User not authenticated');
    
    await _client
        .from('reminders')
        .delete()
        .eq('id', reminderId)
        .eq('user_id', userId);
  }
  
  /// Fuar için hatırlatıcı var mı kontrol et
  Future<Reminder?> getReminderForFair(int fairId) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;
    
    final response = await _client
        .from('reminders')
        .select()
        .eq('user_id', userId)
        .eq('fair_id', fairId)
        .eq('is_sent', false)
        .maybeSingle();
    
    if (response == null) return null;
    return Reminder.fromJson(_mapReminderJson(response));
  }
  
  // Helper: Map database columns to Dart fields
  Map<String, dynamic> _mapReminderJson(Map<String, dynamic> json) {
    return {
      'id': json['id'],
      'userId': json['user_id'],
      'fairId': json['fair_id'],
      'remindAt': json['remind_at'],
      'reminderType': json['reminder_type'],
      'isSent': json['is_sent'],
      'sentAt': json['sent_at'],
      'createdAt': json['created_at'],
    };
  }
}
