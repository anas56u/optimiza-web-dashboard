import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/training_plan_entity.dart';
import '../repositories/training_plan_repository.dart';

class GetTrainingPlanByIdUseCase {
  final TrainingPlanRepository repository;

  GetTrainingPlanByIdUseCase(this.repository);

  Future<Either<Failure, TrainingPlanEntity>> call(int id) {
    return repository.getTrainingPlanById(id);
  }
}
