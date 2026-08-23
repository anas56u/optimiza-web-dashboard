import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/message_repository.dart';

class MarkMessageReadUseCase {
  final MessageRepository repository;

  MarkMessageReadUseCase(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.markAsRead(id);
  }
}
