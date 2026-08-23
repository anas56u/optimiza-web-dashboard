import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/core/errors/failures.dart';
import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';
import 'package:optimiza_dashboard/features/tasks/domain/repositories/task_repository.dart';

class UpdateTaskStatusUseCase {
  final TaskRepository repository;

  UpdateTaskStatusUseCase(this.repository);

  Future<Either<Failure, TaskEntity>> call(int taskId, String status) async {
    return await repository.updateTaskStatus(taskId: taskId, status: status);
  }
}
