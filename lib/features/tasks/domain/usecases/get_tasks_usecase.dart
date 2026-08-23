import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';
import 'package:optimiza_dashboard/features/tasks/domain/repositories/task_repository.dart';
import '../../../../core/errors/failures.dart';

class GetTasksUseCase {
  final TaskRepository repository;
  GetTasksUseCase(this.repository);

  Future<Either<Failure, List<TaskEntity>>> call({int? userId, String? status}) async {
    return await repository.getTasks(userId: userId, status: status);
  }
}