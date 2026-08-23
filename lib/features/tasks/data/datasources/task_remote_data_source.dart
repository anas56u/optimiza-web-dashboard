import 'package:optimiza_dashboard/core/constants/api_constants.dart';
import 'package:optimiza_dashboard/features/tasks/data/models/task_model.dart';
import '../../../../core/network/http_api_client.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getTasks({int? userId, String? status});
  Future<TaskModel> createTask(String title, String description, int supervisorId, int traineeId);
  Future<TaskModel> updateTaskStatus(int taskId, String status);
  Future<void> deleteTask(int taskId);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  final HttpApiClient _apiClient;

  TaskRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<TaskModel>> getTasks({int? userId, String? status}) async {
    final Map<String, dynamic> queryParams = {};
    if (userId != null) queryParams['userId'] = userId;
    if (status != null) queryParams['status'] = status;

    final responseData = await _apiClient.get(
      ApiConstants.tasks, 
      queryParameters: queryParams,
    );

    final List<dynamic> data = responseData['data'] ?? [];
    return data.map((json) => TaskModel.fromJson(json)).toList();
  }

  @override
  Future<TaskModel> createTask(String title, String description, int supervisorId, int traineeId) async {
    final responseData = await _apiClient.post(
      ApiConstants.tasks, 
      body: {
        "title": title,
        "description": description,
        "supervisorId": supervisorId,
        "traineeId": traineeId,
      },
    );
    return TaskModel.fromJson(responseData['data']);
  }

  @override
  Future<TaskModel> updateTaskStatus(int taskId, String status) async {
    final String url = ApiConstants.taskById.replaceAll(':id', taskId.toString());
    
    final responseData = await _apiClient.patch(
      url, 
      body: {
        "status": status,
      },
    );
    return TaskModel.fromJson(responseData['data']);
  }

  @override
  Future<void> deleteTask(int taskId) async {
    final String url = ApiConstants.taskById.replaceAll(':id', taskId.toString());
    
    await _apiClient.delete(url); 
  }
}