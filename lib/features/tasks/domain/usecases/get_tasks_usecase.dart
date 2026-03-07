import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class GetTasksUseCase extends UseCase<List<TaskEntity>, GetTasksParams> {
  final TaskRepository repository;
  GetTasksUseCase({required this.repository});

  @override
  Future<Either<Failure, List<TaskEntity>>> call(GetTasksParams params) {
    return repository.getTasks(
      status: params.status,
      priority: params.priority,
      assigneeId: params.assigneeId,
    );
  }
}

class GetTasksParams extends Equatable {
  final TaskStatus? status;
  final TaskPriority? priority;
  final String? assigneeId;
  const GetTasksParams({this.status, this.priority, this.assigneeId});

  @override
  List<Object?> get props => [status, priority, assigneeId];
}
