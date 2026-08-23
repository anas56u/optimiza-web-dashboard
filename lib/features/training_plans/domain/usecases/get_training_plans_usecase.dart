import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_plan_entity.dart';
import '../repositories/training_plan_repository.dart';

class GetTrainingPlansUseCase {
  final TrainingPlanRepository repository;

  GetTrainingPlansUseCase(this.repository);

  Future<Either<Failure, List<TrainingPlanEntity>>> call() {
    return repository.getTrainingPlans();
  }
}
