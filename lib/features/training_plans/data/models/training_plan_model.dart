import '../../domain/entities/training_plan_entity.dart';

class TrainingPlanTraineeModel extends TrainingPlanTraineeEntity {
  TrainingPlanTraineeModel({
    required super.id,
    required super.name,
    required super.email,
    required super.role,
    super.profileImageUrl,
  });

  factory TrainingPlanTraineeModel.fromJson(Map<String, dynamic> json) {
    return TrainingPlanTraineeModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'profileImageUrl': profileImageUrl,
    };
  }
}

class TrainingPlanModel extends TrainingPlanEntity {
  TrainingPlanModel({
    required super.id,
    required super.description,
    required super.startDate,
    required super.endDate,
    required super.createdAt,
    required super.updatedAt,
    required super.traineeId,
    required super.trainee,
  });

  factory TrainingPlanModel.fromJson(Map<String, dynamic> json) {
    return TrainingPlanModel(
      id: json['id'] as int,
      description: json['description'] as String,
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      traineeId: json['traineeId'] as int,
      trainee: TrainingPlanTraineeModel.fromJson(json['trainee'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'description': description,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'traineeId': traineeId,
      'trainee': (trainee as TrainingPlanTraineeModel).toJson(),
    };
  }
}
