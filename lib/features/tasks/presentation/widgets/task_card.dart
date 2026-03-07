import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import 'priority_badge.dart';

class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onTap;
  const TaskCard({super.key, required this.task, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(task.title,
                      style: AppTypography.subtitle1.copyWith(
                        decoration: task.status == TaskStatus.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                ),
                SizedBox(width: 8.w),
                PriorityBadge(priority: task.priority),
              ]),
              if (task.description.isNotEmpty) ...[
                SizedBox(height: 8.h),
                Text(task.description,
                    style: AppTypography.body2
                        .copyWith(color: AppColors.textSecondaryLight),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ],
              SizedBox(height: 12.h),
              Row(children: [
                const Spacer(),
                if (task.dueDate != null) ...[
                  Icon(Icons.schedule,
                      size: 14.sp,
                      color: task.isOverdue
                          ? AppColors.error
                          : AppColors.textSecondaryLight),
                  SizedBox(width: 4.w),
                  Text(DateFormatter.formatDueDate(task.dueDate!),
                      style: AppTypography.caption.copyWith(
                          color: task.isOverdue
                              ? AppColors.error
                              : AppColors.textSecondaryLight)),
                ],
              ]),
            ],
          ),
        ),
      ),
    );
  }
}