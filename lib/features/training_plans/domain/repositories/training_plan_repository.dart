import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_plan_entity.dart';

abstract class TrainingPlanRepository {
  Future<Either<Failure, List<TrainingPlanEntity>>> getTrainingPlans();
  Future<Either<Failure, TrainingPlanEntity>> getTrainingPlanById(int id);
  Future<Either<Failure, TrainingPlanEntity>> createTrainingPlan({
    required String description,
    required String startDate,
    required String endDate,
    required int traineeId,
  });
  Future<Either<Failure, TrainingPlanEntity>> updateTrainingPlan({
    required int id,
    String? description,
    String? startDate,
    String? endDate,
    int? traineeId,
  });
  Future<Either<Failure, void>> deleteTrainingPlan(int id);
  Future<Either<Failure, List<Map<String, dynamic>>>> getTrainees();
}
