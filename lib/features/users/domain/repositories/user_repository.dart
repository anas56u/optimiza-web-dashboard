import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class UserRepository {
  Future<Either<Failure, List<UserEntity>>> getUsers();
  Future<Either<Failure, UserEntity>> createUser(Map<String, dynamic> data);
  Future<Either<Failure, UserEntity>> updateUser(int id, Map<String, dynamic> data);
  Future<Either<Failure, void>> deleteUser(int id);
  Future<Either<Failure, UserEntity>> uploadProfilePicture(int id, Uint8List imageBytes, String fileName);
}
