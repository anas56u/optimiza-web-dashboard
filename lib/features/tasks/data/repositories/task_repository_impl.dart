import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';
import 'package:optimiza_dashboard/features/tasks/domain/repositories/task_repository.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _remoteDataSource;

  TaskRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<TaskEntity>>> getTasks({int? userId, String? status}) async {
    try {
      final tasks = await _remoteDataSource.getTasks(userId: userId, status: status);
      return Right(tasks);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'حدث خطأ غير متوقع أثناء جلب المهام'));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> createTask({
    required String title,
    required String description,
    required int supervisorId,
    required int traineeId,
  }) async {
    try {
      final task = await _remoteDataSource.createTask(
        title, 
        description, 
        supervisorId, 
        traineeId
      );
      return Right(task);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'حدث خطأ غير متوقع أثناء إنشاء المهمة'));
    }
  }

  @override
  Future<Either<Failure, TaskEntity>> updateTaskStatus({
    required int taskId,
    required String status,
  }) async {
    try {
      final task = await _remoteDataSource.updateTaskStatus(taskId, status);
      return Right(task);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'حدث خطأ غير متوقع أثناء تحديث المهمة'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(int taskId) async {
    try {
      await _remoteDataSource.deleteTask(taskId);
      return const Right(null); // نُرجع null لأن الدالة لا تعيد بيانات عند الحذف
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'حدث خطأ غير متوقع أثناء حذف المهمة'));
    }
  }
}