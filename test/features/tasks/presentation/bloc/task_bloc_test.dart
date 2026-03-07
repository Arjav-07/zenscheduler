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
  late TaskBloc taskBloc;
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

  setUpAll(() {
    registerFallbackValue(const GetTasksParams());
    registerFallbackValue(tTask);
    registerFallbackValue('');
  });

  setUp(() {
    mockGetTasks = MockGetTasksUseCase();
    mockCreateTask = MockCreateTaskUseCase();
    mockUpdateTask = MockUpdateTaskUseCase();
    mockDeleteTask = MockDeleteTaskUseCase();

    taskBloc = TaskBloc(
      getTasksUseCase: mockGetTasks,
      createTaskUseCase: mockCreateTask,
      updateTaskUseCase: mockUpdateTask,
      deleteTaskUseCase: mockDeleteTask,
    );
  });

  tearDown(() => taskBloc.close());

  group('TasksLoadRequested', () {
    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskLoaded] on successful load',
      build: () {
        when(() => mockGetTasks(any()))
            .thenAnswer((_) async => Right([tTask]));
        return taskBloc;
      },
      act: (bloc) => bloc.add(const TasksLoadRequested()),
      expect: () => [
        TaskLoading(),
        TaskLoaded(tasks: [tTask]),
      ],
    );

    blocTest<TaskBloc, TaskState>(
      'emits [TaskLoading, TaskError] on failed load',
      build: () {
        when(() => mockGetTasks(any())).thenAnswer(
          (_) async => const Left(ServerFailure(message: 'Failed to load')),
        );
        return taskBloc;
      },
      act: (bloc) => bloc.add(const TasksLoadRequested()),
      expect: () => [
        TaskLoading(),
        const TaskError(message: 'Failed to load'),
      ],
    );
  });
}
