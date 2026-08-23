import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/http_api_client.dart';
import '../models/notification_model.dart';
import 'notification_remote_data_source.dart';

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final HttpApiClient apiClient;

  NotificationRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<List<NotificationModel>> getNotifications(int userId) async {
    final responseData = await apiClient.get(
      ApiConstants.notifications,
      queryParameters: {'userId': userId},
    );
    final data = responseData['data'] != null
        ? responseData['data'] as List
        : responseData as List;
    return data
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<NotificationModel> createNotification(Map<String, dynamic> data) async {
    final responseData = await apiClient.post(
      ApiConstants.notifications,
      body: data,
    );
    final result = responseData['data'] != null
        ? responseData['data']
        : responseData;
    return NotificationModel.fromJson(result as Map<String, dynamic>);
  }

  @override
  Future<void> markAsRead(int id) async {
    final url = ApiConstants.readNotification.replaceAll(':id', id.toString());
    await apiClient.patch(url);
  }
}
