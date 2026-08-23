import '../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<List<NotificationModel>> getNotifications(int userId);
  Future<NotificationModel> createNotification(Map<String, dynamic> data);
  Future<void> markAsRead(int id);
}
