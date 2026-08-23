import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/message_entity.dart';

abstract class MessageRepository {
  Future<Either<Failure, MessageEntity>> sendMessage(Map<String, dynamic> data);
  Future<Either<Failure, List<MessageEntity>>> getConversation(int user1, int user2);
  Future<Either<Failure, void>> markAsRead(int id);
}
