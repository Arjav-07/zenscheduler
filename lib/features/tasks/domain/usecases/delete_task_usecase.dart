import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/task_repository.dart';

class DeleteTaskUseCase extends UseCase<void, String> {
  final TaskRepository repository;
  DeleteTaskUseCase({required this.repository});

  @override
  Future<Either<Failure, void>> call(String params) =>
      repository.deleteTask(params);
}
