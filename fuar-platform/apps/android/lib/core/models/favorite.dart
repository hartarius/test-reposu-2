import 'package:freezed_annotation/freezed_annotation.dart';

part 'favorite.freezed.dart';
part 'favorite.g.dart';

/// Favori modeli
@freezed
class Favorite with _$Favorite {
  const factory Favorite({
    required String userId,
    required int fairId,
    String? notes,
    DateTime? createdAt,
  }) = _Favorite;

  factory Favorite.fromJson(Map<String, dynamic> json) =>
      _$FavoriteFromJson(json);
}

/// Hatırlatıcı modeli
@freezed
class Reminder with _$Reminder {
  const factory Reminder({
    required int id,
    required String userId,
    required int fairId,
    required DateTime remindAt,
    @Default('push') String reminderType, // push, email, both
    @Default(false) bool isSent,
    DateTime? sentAt,
    DateTime? createdAt,
  }) = _Reminder;

  factory Reminder.fromJson(Map<String, dynamic> json) =>
      _$ReminderFromJson(json);
}
