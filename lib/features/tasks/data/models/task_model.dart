import 'package:optimiza_dashboard/features/tasks/domain/entities/task_entity.dart';


class TaskUserModel extends TaskUserEntity {
  const TaskUserModel({
    required super.id,
    required super.name,
  });

  factory TaskUserModel.fromJson(Map<String, dynamic> json) {
    return TaskUserModel(
      id: json['id'],
      name: json['name'],
    );
  }
}

class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.title,
    required super.status,
    required super.supervisor,
    required super.trainee,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      status: json['status'],
      supervisor: TaskUserModel.fromJson(json['supervisor']),
      trainee: TaskUserModel.fromJson(json['trainee']),
    );
  }
}