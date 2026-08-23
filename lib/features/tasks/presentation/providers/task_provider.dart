import 'package:flutter/material.dart';
import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';
import 'package:optimiza_dashboard/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:optimiza_dashboard/features/tasks/domain/usecases/update_task_status_usecase.dart';
import 'package:optimiza_dashboard/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:optimiza_dashboard/features/tasks/domain/usecases/get_tasks_usecase.dart';

class TaskProvider extends ChangeNotifier {
  final GetTasksUseCase _getTasksUseCase;
  final CreateTaskUseCase _createTaskUseCase;
  final UpdateTaskStatusUseCase _updateTaskStatusUseCase;
  final DeleteTaskUseCase _deleteTaskUseCase;

  TaskProvider(
    this._getTasksUseCase,
    this._createTaskUseCase,
    this._updateTaskStatusUseCase,
    this._deleteTaskUseCase,
  );

  // متغيرات الحالة
  List<TaskEntity> _tasks = [];
  List<TaskEntity> get tasks => _tasks;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // 1. جلب المهام
  Future<void> fetchTasks({int? userId, String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _getTasksUseCase(userId: userId, status: status);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _tasks = [];
        debugPrint('❌ TaskProvider.fetchTasks ERROR: ${failure.message}');
      },
      (taskList) {
        _tasks = taskList;
        debugPrint('✅ TaskProvider.fetchTasks SUCCESS: ${taskList.length} tasks');
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  // 2. إنشاء مهمة جديدة
  Future<bool> createTask(
    String title,
    String description,
    int supervisorId,
    int traineeId,
  ) async {
    _isLoading = true;
    notifyListeners();

    final result = await _createTaskUseCase(
      title,
      description,
      supervisorId,
      traineeId,
    );

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (newTask) {
        _tasks.insert(0, newTask);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // 3. تحديث حالة المهمة
  Future<bool> updateTaskStatus(int taskId, String status) async {
    _isLoading = true;
    notifyListeners();

    final result = await _updateTaskStatusUseCase(taskId, status);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (updatedTask) {
        final index = _tasks.indexWhere((task) => task.id == taskId);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // 4. حذف مهمة
  Future<bool> deleteTask(int taskId) async {
    _isLoading = true;
    notifyListeners();

    final result = await _deleteTaskUseCase(taskId);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (_) {
        _tasks.removeWhere((task) => task.id == taskId);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }
}
