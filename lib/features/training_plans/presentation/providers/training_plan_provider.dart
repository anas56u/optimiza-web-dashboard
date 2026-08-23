import 'package:flutter/material.dart';
import '../../domain/entities/training_plan_entity.dart';
import '../../domain/usecases/create_training_plan_usecase.dart';
import '../../domain/usecases/delete_training_plan_usecase.dart';
import '../../domain/usecases/get_training_plans_usecase.dart';
import '../../domain/usecases/update_training_plan_usecase.dart';
import '../../domain/usecases/get_trainees_usecase.dart';

class TrainingPlanProvider extends ChangeNotifier {
  final GetTrainingPlansUseCase getTrainingPlansUseCase;
  final CreateTrainingPlanUseCase createTrainingPlanUseCase;
  final UpdateTrainingPlanUseCase updateTrainingPlanUseCase;
  final DeleteTrainingPlanUseCase deleteTrainingPlanUseCase;
  final GetTraineesUseCase getTraineesUseCase;

  TrainingPlanProvider({
    required this.getTrainingPlansUseCase,
    required this.createTrainingPlanUseCase,
    required this.updateTrainingPlanUseCase,
    required this.deleteTrainingPlanUseCase,
    required this.getTraineesUseCase,
  });

  List<Map<String, dynamic>> _trainees = [];
  List<Map<String, dynamic>> get trainees => _trainees;

  List<TrainingPlanEntity> _plans = [];
  List<TrainingPlanEntity> get plans => _plans;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPlans() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getTrainingPlansUseCase();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _plans = [];
        debugPrint('❌ TrainingPlanProvider.fetchPlans ERROR: ${failure.message}');
      },
      (plans) {
        _plans = plans;
        debugPrint('✅ TrainingPlanProvider.fetchPlans SUCCESS: ${plans.length} plans');
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchTrainees() async {
    final result = await getTraineesUseCase();
    result.fold(
      (failure) => null,
      (trainees) {
        _trainees = trainees;
        notifyListeners();
      },
    );
  }

  Future<bool> createPlan({
    required String description,
    required String startDate,
    required String endDate,
    required int traineeId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await createTrainingPlanUseCase(
      description: description,
      startDate: startDate,
      endDate: endDate,
      traineeId: traineeId,
    );

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (plan) {
        _plans.insert(0, plan);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updatePlan({
    required int id,
    String? description,
    String? startDate,
    String? endDate,
    int? traineeId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await updateTrainingPlanUseCase(
      id: id,
      description: description,
      startDate: startDate,
      endDate: endDate,
      traineeId: traineeId,
    );

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (plan) {
        final index = _plans.indexWhere((p) => p.id == id);
        if (index != -1) {
          _plans[index] = plan;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> deletePlan(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await deleteTrainingPlanUseCase(id);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (_) {
        _plans.removeWhere((p) => p.id == id);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }
}
