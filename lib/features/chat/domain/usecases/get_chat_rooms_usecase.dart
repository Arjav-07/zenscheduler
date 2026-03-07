import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/chat_room_entity.dart';
import '../repositories/chat_repository.dart';

class GetChatRoomsUseCase extends UseCaseNoParams<List<ChatRoomEntity>> {
  final ChatRepository repository;
  GetChatRoomsUseCase({required this.repository});

  @override
  Future<Either<Failure, List<ChatRoomEntity>>> call() =>
      repository.getChatRooms();
}
