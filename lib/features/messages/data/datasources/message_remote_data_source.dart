import '../models/message_model.dart';

abstract class MessageRemoteDataSource {
  Future<MessageModel> sendMessage(Map<String, dynamic> data);
  Future<List<MessageModel>> getConversation(int user1, int user2);
  Future<void> markAsRead(int id);
}
