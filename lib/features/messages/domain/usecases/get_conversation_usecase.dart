import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/message_entity.dart';
import '../repositories/message_repository.dart';

class GetConversationUseCase {
  final MessageRepository repository;

  GetConversationUseCase(this.repository);

  Future<Either<Failure, List<MessageEntity>>> call(int user1, int user2) {
    return repository.getConversation(user1, user2);
  }
}
