import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/user_repository.dart';
import '../datasources/user_remote_data_source.dart';

class UserRepositoryImpl implements UserRepository {
  final UserRemoteDataSource remoteDataSource;

  UserRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<UserEntity>>> getUsers() async {
    try {
      final users = await remoteDataSource.getUsers();
      return Right(users);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> createUser(Map<String, dynamic> data) async {
    try {
      final user = await remoteDataSource.createUser(data);
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> updateUser(int id, Map<String, dynamic> data) async {
    try {
      final user = await remoteDataSource.updateUser(id, data);
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUser(int id) async {
    try {
      await remoteDataSource.deleteUser(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> uploadProfilePicture(int id, Uint8List imageBytes, String fileName) async {
    try {
      final user = await remoteDataSource.uploadProfilePicture(id, imageBytes, fileName);
      return Right(user);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
