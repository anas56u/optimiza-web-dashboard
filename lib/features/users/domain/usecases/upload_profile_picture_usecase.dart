import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';

class UploadProfilePictureUseCase {
  final UserRepository repository;

  UploadProfilePictureUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(int id, Uint8List imageBytes, String fileName) {
    return repository.uploadProfilePicture(id, imageBytes, fileName);
  }
}
