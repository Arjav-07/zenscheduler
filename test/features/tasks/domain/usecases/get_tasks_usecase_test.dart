import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenscheduler/core/errors/failures.dart';
import 'package:zenscheduler/features/tasks/domain/entities/task_entity.dart';
import 'package:zenscheduler/features/tasks/domain/repositories/task_repository.dart';
import 'package:zenscheduler/features/tasks/domain/usecases/get_tasks_usecase.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late GetTasksUseCase useCase;
  late MockTaskRepository mockRepository;

  final tTasks = [
    TaskEntity(
      id: '1',
      title: 'Test Task',
      description: 'Description',
      priority: TaskPriority.medium,
      status: TaskStatus.todo,
      createdBy: 'user1',
      createdAt: DateTime(2024),
    ),
  ];

  setUp(() {
    mockRepository = MockTaskRepository();
    useCase = GetTasksUseCase(repository: mockRepository);
  });

  group('GetTasksUseCase', () {
    test('should return list of tasks on success', () async {
      when(() => mockRepository.getTasks(
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            assigneeId: any(named: 'assigneeId'),
          )).thenAnswer((_) async => Right(tTasks));

      final result = await useCase(const GetTasksParams());

      expect(result, Right(tTasks));
      verify(() => mockRepository.getTasks(
            status: null,
            priority: null,
            assigneeId: null,
          )).called(1);
    });

    test('should return ServerFailure on failure', () async {
      when(() => mockRepository.getTasks(
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            assigneeId: any(named: 'assigneeId'),
          )).thenAnswer(
        (_) async => const Left(ServerFailure(message: 'Server error')),
      );

      final result = await useCase(const GetTasksParams());

      expect(result, const Left(ServerFailure(message: 'Server error')));
    });
  });
}
