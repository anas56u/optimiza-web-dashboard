import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_plan_entity.dart';
import '../repositories/training_plan_repository.dart';

class UpdateTrainingPlanUseCase {
  final TrainingPlanRepository repository;

  UpdateTrainingPlanUseCase(this.repository);

  Future<Either<Failure, TrainingPlanEntity>> call({
    required int id,
    String? description,
    String? startDate,
    String? endDate,
    int? traineeId,
  }) {
    return repository.updateTrainingPlan(
      id: id,
      description: description,
      startDate: startDate,
      endDate: endDate,
      traineeId: traineeId,
    );
  }
}
