import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({
    required int id,
    required int senderId,
    required int receiverId,
    required String content,
    required bool isRead,
    required DateTime createdAt,
    String? senderName,
    String? receiverName,
  }) : super(
          id: id,
          senderId: senderId,
          receiverId: receiverId,
          content: content,
          isRead: isRead,
          createdAt: createdAt,
          senderName: senderName,
          receiverName: receiverName,
        );

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    // Handle nested sender/receiver objects if the API returns them
    String? senderName;
    String? receiverName;

    if (json['sender'] != null && json['sender'] is Map) {
      senderName = json['sender']['name'] as String?;
    }
    if (json['receiver'] != null && json['receiver'] is Map) {
      receiverName = json['receiver']['name'] as String?;
    }

    return MessageModel(
      id: json['id'] as int,
      senderId: json['senderId'] as int,
      receiverId: json['receiverId'] as int,
      content: json['content'] as String? ?? '',
      isRead: json['readAt'] != null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
      senderName: senderName,
      receiverName: receiverName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
