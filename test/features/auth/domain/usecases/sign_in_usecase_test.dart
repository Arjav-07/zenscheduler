import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenscheduler/features/auth/domain/entities/user_entity.dart';
import 'package:zenscheduler/features/auth/domain/repositories/auth_repository.dart';
import 'package:zenscheduler/features/auth/domain/usecases/sign_in_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late SignInUseCase useCase;
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignInUseCase(repository: mockRepository);
  });

  final tUser = UserEntity(
    id: '1',
    email: 'test@example.com',
    displayName: 'Test User',
    createdAt: DateTime(2024),
  );

  test('should sign in with email and password', () async {
    when(() => mockRepository.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenAnswer((_) async => Right(tUser));

    final result = await useCase(
      const SignInParams(email: 'test@example.com', password: 'password'),
    );

    expect(result, Right(tUser));
    verify(() => mockRepository.signInWithEmail(
          email: 'test@example.com',
          password: 'password',
        )).called(1);
  });
}
