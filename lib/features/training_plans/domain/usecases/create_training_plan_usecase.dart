import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_plan_entity.dart';
import '../repositories/training_plan_repository.dart';

class CreateTrainingPlanUseCase {
  final TrainingPlanRepository repository;

  CreateTrainingPlanUseCase(this.repository);

  Future<Either<Failure, TrainingPlanEntity>> call({
    required String description,
    required String startDate,
    required String endDate,
    required int traineeId,
  }) {
    return repository.createTrainingPlan(
      description: description,
      startDate: startDate,
      endDate: endDate,
      traineeId: traineeId,
    );
  }
}
