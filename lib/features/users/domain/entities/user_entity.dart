class UserEntity {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? jobTitle;
  final String? profileImageUrl;
  final int? departmentId;
  final List<UserEntity> supervisors;
  final List<UserEntity> trainees;

  UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.jobTitle,
    this.profileImageUrl,
    this.departmentId,
    this.supervisors = const [],
    this.trainees = const [],
  });
}
