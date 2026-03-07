import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/chat_room_entity.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, List<ChatRoomEntity>>> getChatRooms();
  Stream<List<MessageEntity>> watchMessages(String roomId);
  Future<Either<Failure, MessageEntity>> sendMessage({
    required String roomId,
    required String content,
    MessageType type = MessageType.text,
  });
}
