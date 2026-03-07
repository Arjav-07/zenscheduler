import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class SendMessageUseCase extends UseCase<MessageEntity, SendMessageParams> {
  final ChatRepository repository;
  SendMessageUseCase({required this.repository});

  @override
  Future<Either<Failure, MessageEntity>> call(SendMessageParams params) =>
      repository.sendMessage(
        roomId: params.roomId,
        content: params.content,
        type: params.type,
      );
}

class SendMessageParams extends Equatable {
  final String roomId;
  final String content;
  final MessageType type;
  const SendMessageParams({
    required this.roomId,
    required this.content,
    this.type = MessageType.text,
  });

  @override
  List<Object?> get props => [roomId, content, type];
}
