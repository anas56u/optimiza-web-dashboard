import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/http_api_client.dart';
import '../models/message_model.dart';
import 'message_remote_data_source.dart';

class MessageRemoteDataSourceImpl implements MessageRemoteDataSource {
  final HttpApiClient apiClient;

  MessageRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<MessageModel> sendMessage(Map<String, dynamic> data) async {
    final responseData = await apiClient.post(
      ApiConstants.messages,
      body: data,
    );
    final result = responseData['data'] != null
        ? responseData['data']
        : responseData;
    return MessageModel.fromJson(result as Map<String, dynamic>);
  }

  @override
  Future<List<MessageModel>> getConversation(int user1, int user2) async {
    final responseData = await apiClient.get(
      ApiConstants.messagesConversation,
      queryParameters: {'user1': user1, 'user2': user2},
    );
    final data = responseData['data'] != null
        ? responseData['data'] as List
        : responseData as List;
    return data
        .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> markAsRead(int id) async {
    final url = ApiConstants.readMessage.replaceAll(':id', id.toString());
    await apiClient.patch(url);
  }
}
