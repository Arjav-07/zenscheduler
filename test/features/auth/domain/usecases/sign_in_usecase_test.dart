import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenscheduler/core/errors/failures.dart';
import 'package:zenscheduler/features/auth/domain/entities/user_entity.dart';
import 'package:zenscheduler/features/auth/domain/repositories/auth_repository.dart';
import 'package:zenscheduler/features/auth/domain/usecases/sign_in_usecase.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late SignInUseCase useCase;
  late MockAuthRepository mockRepository;

  final tUser = UserEntity(
    id: '1',
    email: 'test@example.com',
    displayName: 'Test User',
    createdAt: DateTime(2024),
  );

  setUp(() {
    mockRepository = MockAuthRepository();
    useCase = SignInUseCase(repository: mockRepository);
  });

  group('SignInUseCase', () {
    test('should return UserEntity on successful sign in', () async {
      when(() => mockRepository.signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => Right(tUser));

      final result = await useCase(
        const SignInParams(email: 'test@example.com', password: 'password123'),
      );

      expect(result, Right(tUser));
      verify(() => mockRepository.signInWithEmail(
            email: 'test@example.com',
            password: 'password123',
          )).called(1);
    });

    test('should return AuthFailure on failed sign in', () async {
      when(() => mockRepository.signInWithEmail(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer(
        (_) async => const Left(AuthFailure(message: 'Invalid credentials')),
      );

      final result = await useCase(
        const SignInParams(email: 'test@example.com', password: 'wrong'),
      );

      expect(result, const Left(AuthFailure(message: 'Invalid credentials')));
    });
  });
}
