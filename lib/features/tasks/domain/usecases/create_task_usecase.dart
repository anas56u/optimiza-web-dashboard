import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';
import 'package:optimiza_dashboard/features/tasks/domain/repositories/task_repository.dart';
import '../../../../core/errors/failures.dart';

class CreateTaskUseCase {
  final TaskRepository repository;
  CreateTaskUseCase(this.repository);

  Future<Either<Failure, TaskEntity>> call(String title, String description, int supervisorId, int traineeId) async {
    return await repository.createTask(
      title: title,
      description: description,
      supervisorId: supervisorId,
      traineeId: traineeId,
    );
  }
}