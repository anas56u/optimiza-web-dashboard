import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/core/errors/failures.dart';
import 'package:optimiza_dashboard/features/tasks/domain/repositories/task_repository.dart';

class DeleteTaskUseCase {
  final TaskRepository repository;

  DeleteTaskUseCase(this.repository);

  Future<Either<Failure, void>> call(int taskId) async {
    return await repository.deleteTask(taskId);
  }
}
