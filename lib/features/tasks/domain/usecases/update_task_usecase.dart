import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/task_entity.dart';
import '../repositories/task_repository.dart';

class UpdateTaskUseCase extends UseCase<TaskEntity, TaskEntity> {
  final TaskRepository repository;
  UpdateTaskUseCase({required this.repository});

  @override
  Future<Either<Failure, TaskEntity>> call(TaskEntity params) =>
      repository.updateTask(params);
}
