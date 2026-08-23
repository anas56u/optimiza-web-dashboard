import 'package:flutter/material.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/create_notification_usecase.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/usecases/mark_notification_read_usecase.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/local_notification_service.dart';
import '../../data/models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final GetNotificationsUseCase getNotificationsUseCase;
  final CreateNotificationUseCase createNotificationUseCase;
  final MarkNotificationReadUseCase markNotificationReadUseCase;

  NotificationProvider({
    required this.getNotificationsUseCase,
    required this.createNotificationUseCase,
    required this.markNotificationReadUseCase,
  });

  List<NotificationEntity> _notifications = [];
  List<NotificationEntity> get notifications => _notifications;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSending = false;
  bool get isSending => _isSending;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int? _currentUserId;
  int? get currentUserId => _currentUserId;

  io.Socket? _socket;
  bool _isSocketConnected = false;
  bool get isSocketConnected => _isSocketConnected;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Initializes the WebSocket connection and listens for new notifications
  void initSocket(int userId) {
    _currentUserId = userId;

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
      debugPrint('Notification Socket connected');
      _isSocketConnected = true;
      _socket!.emit('join', userId);
      notifyListeners();
    });

    _socket!.onDisconnect((_) {
      debugPrint('Notification Socket disconnected');
      _isSocketConnected = false;
      notifyListeners();
    });

    _socket!.on('new_notification', (data) {
      debugPrint('New notification received: $data');
      if (data != null && data is Map<String, dynamic>) {
        final newNotification = NotificationModel.fromJson(data);
        
        // Avoid duplicates
        final exists = _notifications.any((n) => n.id == newNotification.id);
        if (!exists) {
          _notifications.insert(0, newNotification); // Insert at the top
          
          // Show Local Notification unless it's a chat message
          if (newNotification.type != 'NEW_MESSAGE') {
            LocalNotificationService.showNotification(
              id: newNotification.id,
              title: newNotification.title,
              body: newNotification.body,
            );
          }
          
          notifyListeners();
        }
      }
    });

    _socket!.connect();
  }

  void disconnectSocket() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isSocketConnected = false;
  }

  Future<void> fetchNotifications(int userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await getNotificationsUseCase(userId);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (notificationsList) {
        _notifications = notificationsList;
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> markAsRead(int id) async {
    final result = await markNotificationReadUseCase(id);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          // Replace with a read version of the notification
          final old = _notifications[index];
          _notifications[index] = NotificationEntity(
            id: old.id,
            userId: old.userId,
            type: old.type,
            title: old.title,
            body: old.body,
            isRead: true,
            createdAt: old.createdAt,
          );
        }
        notifyListeners();
        return true;
      },
    );
  }

  /// Broadcasts a notification to multiple users concurrently using Future.wait.
  /// Since the API only accepts one userId per request, this method loops
  /// through the userIds list and executes POST requests asynchronously.
  Future<bool> sendNotification(
    List<int> userIds,
    String title,
    String body,
  ) async {
    if (userIds.isEmpty) return false;

    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Execute all POST requests concurrently
      final futures = userIds.map((userId) {
        final data = <String, dynamic>{
          'userId': userId,
          'type': 'GENERAL', // Always send GENERAL to satisfy backend
          'title': title,
          'body': body,
        };
        return createNotificationUseCase(data);
      }).toList();

      final results = await Future.wait(futures);

      // Check if any failed
      final failures = results.where((r) => r.isLeft());
      if (failures.isNotEmpty) {
        _errorMessage = 'Failed to send to ${failures.length} user(s)';
        _isSending = false;
        notifyListeners();
        return failures.length < userIds.length; // Partial success
      }

      _isSending = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    disconnectSocket();
    super.dispose();
  }
}
