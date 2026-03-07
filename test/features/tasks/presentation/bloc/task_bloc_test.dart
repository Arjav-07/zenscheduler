import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenscheduler/core/errors/failures.dart';
import 'package:zenscheduler/features/tasks/domain/entities/task_entity.dart';
import 'package:zenscheduler/features/tasks/domain/usecases/create_task_usecase.dart';
import 'package:zenscheduler/features/tasks/domain/usecases/delete_task_usecase.dart';
import 'package:zenscheduler/features/tasks/domain/usecases/get_tasks_usecase.dart';
import 'package:zenscheduler/features/tasks/domain/usecases/update_task_usecase.dart';
import 'package:zenscheduler/features/tasks/presentation/bloc/task_bloc.dart';
import 'package:zenscheduler/features/tasks/presentation/bloc/task_event.dart';
import 'package:zenscheduler/features/tasks/presentation/bloc/task_state.dart';

class MockGetTasksUseCase extends Mock implements GetTasksUseCase {}

class MockCreateTaskUseCase extends Mock implements CreateTaskUseCase {}

class MockUpdateTaskUseCase extends Mock implements UpdateTaskUseCase {}

class MockDeleteTaskUseCase extends Mock implements DeleteTaskUseCase {}

void main() {
  late MockGetTasksUseCase mockGetTasks;
  late MockCreateTaskUseCase mockCreateTask;
  late MockUpdateTaskUseCase mockUpdateTask;
  late MockDeleteTaskUseCase mockDeleteTask;

  final tTask = TaskEntity(
    id: '1',
    title: 'Test Task',
    description: 'Description',
    priority: TaskPriority.medium,
    status: TaskStatus.todo,
    createdBy: 'user1',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockGetTasks = MockGetTasksUseCase();
    mockCreateTask = MockCreateTaskUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockDeleteTask = MockDeleteTaskUseCase();
    registerFallbackValue(const GetTasksParams());
    registerFallbackValue(tTask);
    registerFallbackValue('');
  });

  TaskBloc buildBloc() => TaskBloc(
        getTasksUseCase: mockGetTasks,
        createTaskUseCase: mockCreateTask,
        updateTaskUseCase: mockUpdateTask,
        deleteTaskUseCase: mockDeleteTask,
      );

  test('initial state is TaskInitial', () {
    final bloc = buildBloc();
    expect(bloc.state, isA<TaskInitial>());
    bloc.close();
  });

  blocTest<TaskBloc, TaskState>(
    'emits [TaskLoading, TaskLoaded] when tasks load succeeds',
    build: () {
      when(() => mockGetTasks(any())).thenAnswer((_) async => Right([tTask]));
      return buildBloc();
    },
    act: (b) => b.add(const TasksLoadRequested()),
    expect: () => [isA<TaskLoading>(), isA<TaskLoaded>()],
  );

  blocTest<TaskBloc, TaskState>(
    'emits [TaskLoading, TaskError] when tasks load fails',
    build: () {
      when(() => mockGetTasks(any()))
          .thenAnswer((_) async => const Left(ServerFailure()));
      return buildBloc();
    },
    act: (b) => b.add(const TasksLoadRequested()),
    expect: () => [isA<TaskLoading>(), isA<TaskError>()],
  );

  blocTest<TaskBloc, TaskState>(
    'TaskLoaded has correct counts',
    build: () {
      when(() => mockGetTasks(any())).thenAnswer((_) async => Right([tTask]));
      return buildBloc();
    },
    act: (b) => b.add(const TasksLoadRequested()),
    verify: (b) {
      final state = b.state as TaskLoaded;
      expect(state.todoCount, 1);
      expect(state.inProgressCount, 0);
      expect(state.doneCount, 0);
    },
  );
}
