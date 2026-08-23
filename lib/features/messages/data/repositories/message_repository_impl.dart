import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/message_repository.dart';
import '../datasources/message_remote_data_source.dart';

class MessageRepositoryImpl implements MessageRepository {
  final MessageRemoteDataSource remoteDataSource;

  MessageRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, MessageEntity>> sendMessage(Map<String, dynamic> data) async {
    try {
      final message = await remoteDataSource.sendMessage(data);
      return Right(message);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MessageEntity>>> getConversation(int user1, int user2) async {
    try {
      final messages = await remoteDataSource.getConversation(user1, user2);
      return Right(messages);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(int id) async {
    try {
      await remoteDataSource.markAsRead(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.details));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
