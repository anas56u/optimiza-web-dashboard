import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<TaskEntity>>> getTasks({int? userId, String? status});

  Future<Either<Failure, TaskEntity>> createTask({
    required String title,
    required String description,
    required int supervisorId,
    required int traineeId,
  });

  Future<Either<Failure, TaskEntity>> updateTaskStatus({
    required int taskId,
    required String status,
  });

  Future<Either<Failure, void>> deleteTask(int taskId);
}