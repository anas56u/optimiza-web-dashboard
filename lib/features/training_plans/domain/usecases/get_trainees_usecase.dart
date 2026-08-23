import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/training_plan_repository.dart';

class GetTraineesUseCase {
  final TrainingPlanRepository repository;

  GetTraineesUseCase(this.repository);

  Future<Either<Failure, List<Map<String, dynamic>>>> call() {
    return repository.getTrainees();
  }
}
