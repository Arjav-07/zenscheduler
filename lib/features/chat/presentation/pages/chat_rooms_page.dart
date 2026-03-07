import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../injection_container.dart';
import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import '../widgets/chat_room_tile.dart';

class ChatRoomsPage extends StatelessWidget {
  const ChatRoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ChatBloc>()..add(ChatRoomsLoadRequested()),
      child: Scaffold(
        appBar: AppBar(
            title: Text(AppStrings.chat, style: AppTypography.heading3)),
        body: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            if (state is ChatLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is ChatError) {
              return Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 48.sp, color: AppColors.error),
                      SizedBox(height: 16.h),
                      Text(state.message),
                    ]),
              );
            }
            if (state is ChatRoomsLoaded) {
              if (state.rooms.isEmpty) {
                return Center(
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 64.sp,
                            color: AppColors.textSecondaryLight),
                        SizedBox(height: 16.h),
                        Text(AppStrings.noChatRooms,
                            style: AppTypography.body2.copyWith(
                                color: AppColors.textSecondaryLight)),
                      ]),
                );
              }
              return ListView.separated(
                itemCount: state.rooms.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final room = state.rooms[i];
                  return ChatRoomTile(
                      room: room,
                      onTap: () => context
                          .go('/chat/${room.id}?name=${room.name}'));
                },
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}