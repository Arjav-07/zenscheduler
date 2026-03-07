import 'package:equatable/equatable.dart';

import '../../domain/entities/task_entity.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class TasksLoadRequested extends TaskEvent {
  final TaskStatus? status;
  final TaskPriority? priority;
  const TasksLoadRequested({this.status, this.priority});

  @override
  List<Object?> get props => [status, priority];
}

class TaskCreateRequested extends TaskEvent {
  final TaskEntity task;
  const TaskCreateRequested({required this.task});

  @override
  List<Object?> get props => [task];
}

class TaskUpdateRequested extends TaskEvent {
  final TaskEntity task;
  const TaskUpdateRequested({required this.task});

  @override
  List<Object?> get props => [task];
}

class TaskDeleteRequested extends TaskEvent {
  final String taskId;
  const TaskDeleteRequested({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

class TaskStatusChanged extends TaskEvent {
  final String taskId;
  final TaskStatus newStatus;
  const TaskStatusChanged({required this.taskId, required this.newStatus});

  @override
  List<Object?> get props => [taskId, newStatus];
}