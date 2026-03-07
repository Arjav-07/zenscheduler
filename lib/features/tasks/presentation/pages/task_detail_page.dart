import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/priority_badge.dart';

class TaskDetailPage extends StatelessWidget {
  final String taskId;
  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        TaskEntity? task;
        if (state is TaskLoaded) {
          task = state.tasks.where((t) => t.id == taskId).firstOrNull;
        }
        if (task == null) {
          return Scaffold(
              appBar: AppBar(),
              body: const Center(child: Text('Task not found')));
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Task Details'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'delete') {
                    context
                        .read<TaskBloc>()
                        .add(TaskDeleteRequested(taskId: task!.id));
                    context.pop();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete',
                          style: TextStyle(color: Colors.red))),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(task.title, style: AppTypography.heading2),
                SizedBox(height: 16.h),
                Row(children: [
                  PriorityBadge(priority: task.priority),
                  SizedBox(width: 8.w),
                  DropdownButton<TaskStatus>(
                    value: task.status,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(8.r),
                    items: TaskStatus.values
                        .map((s) => DropdownMenuItem(
                            value: s, child: Text(s.name)))
                        .toList(),
                    onChanged: (s) {
                      if (s != null) {
                        context.read<TaskBloc>().add(TaskStatusChanged(
                            taskId: task!.id, newStatus: s));
                      }
                    },
                  ),
                ]),
                SizedBox(height: 24.h),
                Text('Description', style: AppTypography.subtitle2),
                SizedBox(height: 8.h),
                Text(
                  task.description.isEmpty
                      ? 'No description'
                      : task.description,
                  style: AppTypography.body2
                      .copyWith(color: AppColors.textSecondaryLight),
                ),
                SizedBox(height: 24.h),
                _Detail(Icons.calendar_today, 'Created',
                    DateFormatter.formatDateTime(task.createdAt)),
                if (task.dueDate != null)
                  _Detail(Icons.schedule, 'Due',
                      DateFormatter.formatDueDate(task.dueDate!),
                      color: task.isOverdue ? AppColors.error : null),
                if (task.tags.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  Wrap(
                    spacing: 8.w,
                    children: task.tags
                        .map((t) => Chip(label: Text(t)))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Detail extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;
  const _Detail(this.icon, this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(children: [
        Icon(icon, size: 20.sp, color: AppColors.textSecondaryLight),
        SizedBox(width: 12.w),
        Text('$label: ', style: AppTypography.body2),
        Expanded(
          child: Text(value,
              style: AppTypography.body2.copyWith(
                  color: color ?? AppColors.textPrimaryLight,
                  fontWeight: FontWeight.w500)),
        ),
      ]),
    );
  }
}