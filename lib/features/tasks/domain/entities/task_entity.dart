class TaskUserEntity {
  final int id;
  final String name;

  const TaskUserEntity({
    required this.id,
    required this.name,
  });
}

class TaskEntity {
  final int id;
  final String title;
  final String status; 
  final TaskUserEntity supervisor;
  final TaskUserEntity trainee;

  const TaskEntity({
    required this.id,
    required this.title,
    required this.status,
    required this.supervisor,
    required this.trainee,
  });
}