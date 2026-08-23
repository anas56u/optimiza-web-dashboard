import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/http_api_client.dart';
import '../models/training_plan_model.dart';

abstract class TrainingPlanRemoteDataSource {
  Future<List<TrainingPlanModel>> getTrainingPlans();
  Future<TrainingPlanModel> getTrainingPlanById(int id);
  Future<TrainingPlanModel> createTrainingPlan(Map<String, dynamic> data);
  Future<TrainingPlanModel> updateTrainingPlan(int id, Map<String, dynamic> data);
  Future<void> deleteTrainingPlan(int id);
  Future<List<Map<String, dynamic>>> getTrainees();
}

class TrainingPlanRemoteDataSourceImpl implements TrainingPlanRemoteDataSource {
  final HttpApiClient apiClient;

  TrainingPlanRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<TrainingPlanModel>> getTrainingPlans() async {
    final responseData = await apiClient.get(ApiConstants.trainingPlans);
    // Assuming backend also wraps getTrainingPlans in 'data'
    final data = responseData['data'] != null ? responseData['data'] as List : responseData as List;
    return data
        .map((e) => TrainingPlanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TrainingPlanModel> getTrainingPlanById(int id) async {
    final url = ApiConstants.trainingPlanById.replaceAll(':id', id.toString());
    final responseData = await apiClient.get(url);
    final data = responseData['data'] != null ? responseData['data'] : responseData;
    return TrainingPlanModel.fromJson(data as Map<String, dynamic>);
  }

  @override
  Future<TrainingPlanModel> createTrainingPlan(Map<String, dynamic> data) async {
    final responseData = await apiClient.post(ApiConstants.trainingPlans, body: data);
    final result = responseData['data'] != null ? responseData['data'] : responseData;
    return TrainingPlanModel.fromJson(result as Map<String, dynamic>);
  }

  @override
  Future<TrainingPlanModel> updateTrainingPlan(int id, Map<String, dynamic> data) async {
    final url = ApiConstants.trainingPlanById.replaceAll(':id', id.toString());
    final responseData = await apiClient.patch(url, body: data);
    final result = responseData['data'] != null ? responseData['data'] : responseData;
    return TrainingPlanModel.fromJson(result as Map<String, dynamic>);
  }

  @override
  Future<void> deleteTrainingPlan(int id) async {
    final url = ApiConstants.trainingPlanById.replaceAll(':id', id.toString());
    await apiClient.delete(url);
  }

  @override
  Future<List<Map<String, dynamic>>> getTrainees() async {
    final responseData = await apiClient.get(ApiConstants.users);
    final usersList = responseData['data'] != null ? responseData['data'] as List : responseData as List;
    final users = List<Map<String, dynamic>>.from(usersList);
    return users.where((u) => u['role'] == 'TRAINEE').toList();
  }
}
