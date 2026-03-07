import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  ChatRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ChatRoomEntity>>> getChatRooms() async {
    try {
      return Right(await remoteDataSource.getChatRooms());
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Stream<List<MessageEntity>> watchMessages(String roomId) =>
      remoteDataSource.watchMessages(roomId);

  @override
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String roomId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    try {
      return Right(await remoteDataSource.sendMessage(
          roomId: roomId, content: content, type: type));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }
}