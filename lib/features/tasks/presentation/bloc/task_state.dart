import 'package:equatable/equatable.dart';

import '../../domain/entities/task_entity.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskEntity> tasks;
  final TaskStatus? filterStatus;
  final TaskPriority? filterPriority;
  const TaskLoaded({
    required this.tasks,
    this.filterStatus,
    this.filterPriority,
  });

  int get todoCount =>
      tasks.where((t) => t.status == TaskStatus.todo).length;
  int get inProgressCount =>
      tasks.where((t) => t.status == TaskStatus.inProgress).length;
  int get doneCount =>
      tasks.where((t) => t.status == TaskStatus.done).length;
  int get overdueCount => tasks.where((t) => t.isOverdue).length;

  @override
  List<Object?> get props => [tasks, filterStatus, filterPriority];
}

class TaskError extends TaskState {
  final String message;
  const TaskError({required this.message});

  @override
  List<Object?> get props => [message];
}
