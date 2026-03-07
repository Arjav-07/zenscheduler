import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../injection_container.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bar.dart';

class TasksPage extends StatelessWidget {
  const TasksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TaskBloc>()..add(const TasksLoadRequested()),
      child: const _TasksView(),
    );
  }
}

class _TasksView extends StatelessWidget {
  const _TasksView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(AppStrings.tasks, style: AppTypography.heading3)),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TaskError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline,
                      size: 48.sp, color: AppColors.error),
                  SizedBox(height: 16.h),
                  Text(state.message, style: AppTypography.body2),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () => context
                        .read<TaskBloc>()
                        .add(const TasksLoadRequested()),
                    child: const Text(AppStrings.retry),
                  ),
                ],
              ),
            );
          }
          if (state is TaskLoaded) {
            return Column(children: [
              SizedBox(height: 8.h),
              TaskFilterBar(
                selectedStatus: state.filterStatus,
                onStatusChanged: (s) => context
                    .read<TaskBloc>()
                    .add(TasksLoadRequested(status: s)),
              ),
              SizedBox(height: 8.h),
              Expanded(
                child: state.tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.task_outlined,
                                size: 64.sp,
                                color: AppColors.textSecondaryLight),
                            SizedBox(height: 16.h),
                            Text(AppStrings.noTasks,
                                style: AppTypography.body2.copyWith(
                                    color: AppColors.textSecondaryLight)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          context
                              .read<TaskBloc>()
                              .add(const TasksLoadRequested());
                        },
                        child: ListView.builder(
                          padding: EdgeInsets.only(bottom: 80.h),
                          itemCount: state.tasks.length,
                          itemBuilder: (context, i) {
                            final task = state.tasks[i];
                            return TaskCard(
                              task: task,
                              onTap: () =>
                                  context.go('/home/task/${task.id}'),
                            );
                          },
                        ),
                      ),
              ),
            ]);
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/home/create-task'),
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }
}