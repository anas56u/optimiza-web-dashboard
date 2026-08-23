import 'package:dartz/dartz.dart';
import 'package:optimiza_dashboard/features/auth/domain/entities/auth_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class AuthRepository {
  
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

}