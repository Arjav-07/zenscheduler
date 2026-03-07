import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_typography.dart';
import '../../domain/entities/task_entity.dart';

class TaskFilterBar extends StatelessWidget {
  final TaskStatus? selectedStatus;
  final ValueChanged<TaskStatus?> onStatusChanged;
  const TaskFilterBar(
      {super.key, this.selectedStatus, required this.onStatusChanged});

  String _label(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo:
        return 'To Do';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.review:
        return 'Review';
      case TaskStatus.done:
        return 'Done';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        children: [
          _Chip(
              label: 'All',
              selected: selectedStatus == null,
              onTap: () => onStatusChanged(null)),
          SizedBox(width: 8.w),
          ...TaskStatus.values.map((s) => Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: _Chip(
                  label: _label(s),
                  selected: selectedStatus == s,
                  onTap: () => onStatusChanged(s),
                ),
              )),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Chip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
              color: selected ? AppColors.primary : AppColors.divider),
        ),
        child: Text(label,
            style: AppTypography.caption.copyWith(
              color:
                  selected ? Colors.white : AppColors.textSecondaryLight,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            )),
      ),
    );
  }
}