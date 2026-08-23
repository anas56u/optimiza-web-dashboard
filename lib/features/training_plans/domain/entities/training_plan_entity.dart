class TrainingPlanTraineeEntity {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? profileImageUrl;

  TrainingPlanTraineeEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImageUrl,
  });
}

class TrainingPlanEntity {
  final int id;
  final String description;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int traineeId;
  final TrainingPlanTraineeEntity trainee;

  TrainingPlanEntity({
    required this.id,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.updatedAt,
    required this.traineeId,
    required this.trainee,
  });
}
