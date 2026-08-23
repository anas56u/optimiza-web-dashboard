import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  UserModel({
    required int id,
    required String name,
    required String email,
    required String role,
    String? jobTitle,
    String? profileImageUrl,
    int? departmentId,
    List<UserEntity> supervisors = const [],
    List<UserEntity> trainees = const [],
  }) : super(
          id: id,
          name: name,
          email: email,
          role: role,
          jobTitle: jobTitle,
          profileImageUrl: profileImageUrl,
          departmentId: departmentId,
          supervisors: supervisors,
          trainees: trainees,
        );

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'TRAINEE',
      jobTitle: json['jobTitle'] as String?,
      profileImageUrl: json['profileImageUrl'] as String?,
      departmentId: json['departmentId'] as int?,
      supervisors: json['associatedUsers'] != null && (json['role'] == 'TRAINEE' || json['role'] == 'EMPLOYEE')
          ? (json['associatedUsers'] as List)
              .map((i) => UserModel.fromJson(i as Map<String, dynamic>))
              .toList()
          : (json['supervisors'] != null
              ? (json['supervisors'] as List)
                  .map((i) => UserModel.fromJson(i as Map<String, dynamic>))
                  .toList()
              : []),
      trainees: json['associatedUsers'] != null && json['role'] == 'SUPERVISOR'
          ? (json['associatedUsers'] as List)
              .map((i) => UserModel.fromJson(i as Map<String, dynamic>))
              .toList()
          : (json['trainees'] != null
              ? (json['trainees'] as List)
                  .map((i) => UserModel.fromJson(i as Map<String, dynamic>))
                  .toList()
              : []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'jobTitle': jobTitle,
      'profileImageUrl': profileImageUrl,
      'departmentId': departmentId,
      'supervisors': supervisors.map((s) => (s as UserModel).toJson()).toList(),
      'trainees': trainees.map((t) => (t as UserModel).toJson()).toList(),
    };
  }
}
