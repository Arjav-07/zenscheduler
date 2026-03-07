import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/chat_room_entity.dart';

class ChatRoomTile extends StatelessWidget {
  final ChatRoomEntity room;
  final VoidCallback onTap;
  const ChatRoomTile({super.key, required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding:
          EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      leading: CircleAvatar(
        radius: 24.r,
        backgroundColor: AppColors.primaryLight,
        child: Text(
            room.name.isNotEmpty ? room.name[0].toUpperCase() : '?',
            style: AppTypography.heading3.copyWith(color: Colors.white)),
      ),
      title: Text(room.name, style: AppTypography.subtitle2),
      subtitle: room.lastMessage != null
          ? Text(room.lastMessage!,
              style: AppTypography.body2
                  .copyWith(color: AppColors.textSecondaryLight),
              maxLines: 1,
              overflow: TextOverflow.ellipsis)
          : null,
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (room.lastMessageAt != null)
            Text(DateFormatter.formatChatTime(room.lastMessageAt!),
                style: AppTypography.caption
                    .copyWith(color: AppColors.textSecondaryLight)),
          if (room.unreadCount > 0) ...[
            SizedBox(height: 4.h),
            Container(
              padding:
                  EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10.r)),
              child: Text('${room.unreadCount}',
                  style: AppTypography.caption
                      .copyWith(color: Colors.white, fontSize: 10.sp)),
            ),
          ],
        ],
      ),
    );
  }
}