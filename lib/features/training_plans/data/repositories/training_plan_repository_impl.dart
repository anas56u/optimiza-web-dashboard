import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/training_plan_entity.dart';
import '../../domain/repositories/training_plan_repository.dart';
import '../datasources/training_plan_remote_data_source.dart';

class TrainingPlanRepositoryImpl implements TrainingPlanRepository {
  final TrainingPlanRemoteDataSource remoteDataSource;

  TrainingPlanRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<TrainingPlanEntity>>> getTrainingPlans() async {
    try {
      final plans = await remoteDataSource.getTrainingPlans();
      return Right(plans);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'خطأ في معالجة البيانات: $e'));
    }
  }

  @override
  Future<Either<Failure, TrainingPlanEntity>> getTrainingPlanById(int id) async {
    try {
      final plan = await remoteDataSource.getTrainingPlanById(id);
      return Right(plan);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'خطأ في معالجة البيانات: $e'));
    }
  }

  @override
  Future<Either<Failure, TrainingPlanEntity>> createTrainingPlan({
    required String description,
    required String startDate,
    required String endDate,
    required int traineeId,
  }) async {
    try {
      final plan = await remoteDataSource.createTrainingPlan({
        'description': description,
        'startDate': startDate,
        'endDate': endDate,
        'traineeId': traineeId,
      });
      return Right(plan);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'خطأ في معالجة البيانات: $e'));
    }
  }

  @override
  Future<Either<Failure, TrainingPlanEntity>> updateTrainingPlan({
    required int id,
    String? description,
    String? startDate,
    String? endDate,
    int? traineeId,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (description != null) data['description'] = description;
      if (startDate != null) data['startDate'] = startDate;
      if (endDate != null) data['endDate'] = endDate;
      if (traineeId != null) data['traineeId'] = traineeId;

      final plan = await remoteDataSource.updateTrainingPlan(id, data);
      return Right(plan);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'خطأ في معالجة البيانات: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTrainingPlan(int id) async {
    try {
      await remoteDataSource.deleteTrainingPlan(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'خطأ في معالجة البيانات: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> getTrainees() async {
    try {
      final trainees = await remoteDataSource.getTrainees();
      return Right(trainees);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: 'خطأ في معالجة البيانات: $e'));
    }
  }
}
