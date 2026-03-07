import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_chat_rooms_usecase.dart';
import '../../domain/usecases/get_messages_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final GetChatRoomsUseCase getChatRoomsUseCase;
  final GetMessagesUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  StreamSubscription? _messagesSub;

  ChatBloc({
    required this.getChatRoomsUseCase,
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
  }) : super(ChatInitial()) {
    on<ChatRoomsLoadRequested>(_onRoomsLoad);
    on<ChatMessagesRequested>(_onMessagesReq);
    on<ChatSendMessageRequested>(_onSend);
    on<ChatMessagesUpdated>(_onUpdated);
  }

  Future<void> _onRoomsLoad(
      ChatRoomsLoadRequested e, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    final r = await getChatRoomsUseCase();
    r.fold((f) => emit(ChatError(message: f.message)),
        (rooms) => emit(ChatRoomsLoaded(rooms: rooms)));
  }

  Future<void> _onMessagesReq(
      ChatMessagesRequested e, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    await _messagesSub?.cancel();
    _messagesSub = getMessagesUseCase(e.roomId)
        .listen((msgs) => add(ChatMessagesUpdated(messages: msgs)));
  }

  void _onUpdated(ChatMessagesUpdated e, Emitter<ChatState> emit) {
    emit(ChatMessagesLoaded(messages: e.messages));
  }

  Future<void> _onSend(
      ChatSendMessageRequested e, Emitter<ChatState> emit) async {
    final r = await sendMessageUseCase(
        SendMessageParams(roomId: e.roomId, content: e.content));
    r.fold((f) => emit(ChatError(message: f.message)), (_) {});
  }

  @override
  Future<void> close() {
    _messagesSub?.cancel();
    return super.close();
  }
}