import 'package:equatable/equatable.dart';

import '../../domain/entities/message_entity.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatRoomsLoadRequested extends ChatEvent {}

class ChatMessagesRequested extends ChatEvent {
  final String roomId;
  const ChatMessagesRequested({required this.roomId});

  @override
  List<Object?> get props => [roomId];
}

class ChatSendMessageRequested extends ChatEvent {
  final String roomId;
  final String content;
  const ChatSendMessageRequested({required this.roomId, required this.content});

  @override
  List<Object?> get props => [roomId, content];
}

class ChatMessagesUpdated extends ChatEvent {
  final List<MessageEntity> messages;
  const ChatMessagesUpdated({required this.messages});

  @override
  List<Object?> get props => [messages];
}
