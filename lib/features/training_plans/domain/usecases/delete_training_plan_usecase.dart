import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/training_plan_repository.dart';

class DeleteTrainingPlanUseCase {
  final TrainingPlanRepository repository;

  DeleteTrainingPlanUseCase(this.repository);

  Future<Either<Failure, void>> call(int id) {
    return repository.deleteTrainingPlan(id);
  }
}
