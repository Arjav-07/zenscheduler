import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/create_task_usecase.dart';
import '../../domain/usecases/delete_task_usecase.dart';
import '../../domain/usecases/get_tasks_usecase.dart';
import '../../domain/usecases/update_task_usecase.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final GetTasksUseCase getTasksUseCase;
  final CreateTaskUseCase createTaskUseCase;
  final UpdateTaskUseCase updateTaskUseCase;
  final DeleteTaskUseCase deleteTaskUseCase;

  List<TaskEntity> _allTasks = [];

  TaskBloc({
    required this.getTasksUseCase,
    required this.createTaskUseCase,
    required this.updateTaskUseCase,
    required this.deleteTaskUseCase,
  }) : super(TaskInitial()) {
    on<TasksLoadRequested>(_onLoad);
    on<TaskCreateRequested>(_onCreate);
    on<TaskUpdateRequested>(_onUpdate);
    on<TaskDeleteRequested>(_onDelete);
    on<TaskStatusChanged>(_onStatusChanged);
  }

  Future<void> _onLoad(
      TasksLoadRequested event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    final result = await getTasksUseCase(
        GetTasksParams(status: event.status, priority: event.priority));
    result.fold(
      (f) => emit(TaskError(message: f.message)),
      (tasks) {
        _allTasks = tasks;
        emit(TaskLoaded(
            tasks: tasks,
            filterStatus: event.status,
            filterPriority: event.priority));
      },
    );
  }

  Future<void> _onCreate(
      TaskCreateRequested event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    final result = await createTaskUseCase(event.task);
    result.fold(
      (f) => emit(TaskError(message: f.message)),
      (task) {
        _allTasks = [task, ..._allTasks];
        emit(TaskLoaded(tasks: _allTasks));
      },
    );
  }

  Future<void> _onUpdate(
      TaskUpdateRequested event, Emitter<TaskState> emit) async {
    final result = await updateTaskUseCase(event.task);
    result.fold(
      (f) => emit(TaskError(message: f.message)),
      (task) {
        _allTasks = _allTasks.map((t) => t.id == task.id ? task : t).toList();
        emit(TaskLoaded(tasks: _allTasks));
      },
    );
  }

  Future<void> _onDelete(
      TaskDeleteRequested event, Emitter<TaskState> emit) async {
    final result = await deleteTaskUseCase(event.taskId);
    result.fold(
      (f) => emit(TaskError(message: f.message)),
      (_) {
        _allTasks = _allTasks.where((t) => t.id != event.taskId).toList();
        emit(TaskLoaded(tasks: _allTasks));
      },
    );
  }

  Future<void> _onStatusChanged(
      TaskStatusChanged event, Emitter<TaskState> emit) async {
    final idx = _allTasks.indexWhere((t) => t.id == event.taskId);
    if (idx == -1) return;
    final old = _allTasks[idx];
    final updated = TaskEntity(
      id: old.id,
      title: old.title,
      description: old.description,
      priority: old.priority,
      status: event.newStatus,
      createdBy: old.createdBy,
      assigneeId: old.assigneeId,
      assigneeName: old.assigneeName,
      createdAt: old.createdAt,
      dueDate: old.dueDate,
      completedAt:
          event.newStatus == TaskStatus.done ? DateTime.now() : null,
      tags: old.tags,
      chatRoomId: old.chatRoomId,
    );
    add(TaskUpdateRequested(task: updated));
  }
}