import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications(int userId);
  Future<Either<Failure, NotificationEntity>> createNotification(Map<String, dynamic> data);
  Future<Either<Failure, void>> markAsRead(int id);
}
