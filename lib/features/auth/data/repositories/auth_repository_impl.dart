import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/core/errors/exceptions.dart';
import 'package:optimiza_dashboard/core/errors/failures.dart';
import 'package:optimiza_dashboard/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:optimiza_dashboard/features/auth/domain/entities/auth_entity.dart';
import 'package:optimiza_dashboard/features/auth/domain/repositories/auth_repository.dart';

class RepositoryImpl implements AuthRepository {
  final RemoteDataSource _remoteDataSource;
  RepositoryImpl(this._remoteDataSource);
  @override
  Future<Either<Failure, UserEntity>> login({
    required String email, 
    required String password
  }) async {
    try {
      final userModel = await _remoteDataSource.login(email, password);
      
      return Right(userModel);
      
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
      
    } catch (e) {
      return Left(ServerFailure(message: 'حدث خطأ غير متوقع: $e'));
    }
  }
}