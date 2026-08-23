import 'package:flutter/material.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../../core/constants/api_constants.dart';
import '../../data/models/message_model.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/get_conversation_usecase.dart';
import '../../domain/usecases/mark_message_read_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';

class MessageProvider extends ChangeNotifier {
  final GetConversationUseCase getConversationUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final MarkMessageReadUseCase markMessageReadUseCase;

  MessageProvider({
    required this.getConversationUseCase,
    required this.sendMessageUseCase,
    required this.markMessageReadUseCase,
  });

  List<MessageEntity> _messages = [];
  List<MessageEntity> get messages => _messages;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int? _currentUserId;
  int? get currentUserId => _currentUserId;

  int? _selectedUserId;
  int? get selectedUserId => _selectedUserId;

  io.Socket? _socket;
  bool _isSocketConnected = false;
  bool get isSocketConnected => _isSocketConnected;

  /// Initializes the WebSocket connection and joins with the current userId.
  void initSocket(int userId) {
    _currentUserId = userId;

    // Disconnect previous socket if exists
    _socket?.disconnect();
    _socket?.dispose();

    _socket = io.io(
      ApiConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );

    _socket!.onConnect((_) {
      debugPrint('Socket connected');
      _isSocketConnected = true;

      // Emit join event with userId
      _socket!.emit('join', userId);
      notifyListeners();
    });

    _socket!.onDisconnect((_) {
      debugPrint('Socket disconnected');
      _isSocketConnected = false;
      notifyListeners();
    });

    _socket!.onConnectError((error) {
      debugPrint('Socket connection error: $error');
      _isSocketConnected = false;
      notifyListeners();
    });

    // Listen for new messages in real-time
    _socket!.on('new_message', (data) {
      debugPrint('New message received: $data');
      if (data != null && data is Map<String, dynamic>) {
        final newMessage = MessageModel.fromJson(data);

        // Only append if message belongs to the current conversation
        if (_selectedUserId != null &&
            ((newMessage.senderId == _currentUserId &&
                    newMessage.receiverId == _selectedUserId) ||
                (newMessage.senderId == _selectedUserId &&
                    newMessage.receiverId == _currentUserId))) {
          // Avoid duplicates
          final exists = _messages.any((m) => m.id == newMessage.id);
          if (!exists) {
            _messages.add(newMessage);
            notifyListeners();
          }
        }
      }
    });

    _socket!.connect();
  }

  /// Disconnects the WebSocket gracefully.
  void disconnectSocket() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isSocketConnected = false;
  }

  /// Sets the selected user and fetches the conversation history.
  Future<void> selectUser(int otherUserId) async {
    _selectedUserId = otherUserId;
    notifyListeners();
    await fetchConversation(otherUserId);
  }

  /// Fetches the conversation history between the current user and another user.
  Future<void> fetchConversation(int otherUserId) async {
    if (_currentUserId == null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getConversationUseCase(_currentUserId!, otherUserId);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (messagesList) {
        _messages = messagesList;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Sends a message to the selected user.
  Future<bool> sendMessage(int receiverId, String content) async {
    if (_currentUserId == null || content.trim().isEmpty) return false;

    final data = {
      'senderId': _currentUserId,
      'receiverId': receiverId,
      'content': content.trim(),
    };

    final result = await sendMessageUseCase(data);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (message) {
        // Append the sent message to the local conversation state
        // (the socket event may also deliver it, so we check for duplicates)
        final exists = _messages.any((m) => m.id == message.id);
        if (!exists) {
          _messages.add(message);
        }
        notifyListeners();
        return true;
      },
    );
  }

  /// Marks a message as read.
  Future<bool> markAsRead(int id) async {
    final result = await markMessageReadUseCase(id);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        final index = _messages.indexWhere((m) => m.id == id);
        if (index != -1) {
          final old = _messages[index];
          _messages[index] = MessageEntity(
            id: old.id,
            senderId: old.senderId,
            receiverId: old.receiverId,
            content: old.content,
            isRead: true,
            createdAt: old.createdAt,
            senderName: old.senderName,
            receiverName: old.receiverName,
          );
        }
        notifyListeners();
        return true;
      },
    );
  }

  @override
  void dispose() {
    disconnectSocket();
    super.dispose();
  }
}
