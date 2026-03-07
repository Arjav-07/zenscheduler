import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_typography.dart';
import '../../../../injection_container.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatPage extends StatelessWidget {
  final String roomId;
  final String roomName;
  const ChatPage(
      {super.key, required this.roomId, required this.roomName});

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    return BlocProvider(
      create: (_) =>
          sl<ChatBloc>()..add(ChatMessagesRequested(roomId: roomId)),
      child: Scaffold(
        appBar: AppBar(
            title: Text(roomName, style: AppTypography.subtitle1)),
        body: Column(children: [
          Expanded(
            child: BlocBuilder<ChatBloc, ChatState>(
              builder: (context, state) {
                if (state is ChatLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ChatMessagesLoaded) {
                  if (state.messages.isEmpty) {
                    return Center(
                        child: Text('No messages yet. Say hello! 👋',
                            style: AppTypography.body2));
                  }
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    itemCount: state.messages.length,
                    itemBuilder: (_, i) {
                      final msg = state.messages[i];
                      return MessageBubble(
                          message: msg,
                          isMine: msg.senderId == currentUserId);
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          Builder(
            builder: (context) => ChatInputBar(
              onSend: (content) => context.read<ChatBloc>().add(
                  ChatSendMessageRequested(
                      roomId: roomId, content: content)),
            ),
          ),
        ]),
      ),
    );
  }
}