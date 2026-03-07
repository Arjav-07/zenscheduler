import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:zenscheduler/core/errors/failures.dart';
import 'package:zenscheduler/features/auth/domain/entities/user_entity.dart';
import 'package:zenscheduler/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:zenscheduler/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:zenscheduler/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:zenscheduler/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:zenscheduler/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:zenscheduler/features/auth/presentation/bloc/auth_event.dart';
import 'package:zenscheduler/features/auth/presentation/bloc/auth_state.dart';

class MockSignInUseCase extends Mock implements SignInUseCase {}

class MockSignUpUseCase extends Mock implements SignUpUseCase {}

class MockSignOutUseCase extends Mock implements SignOutUseCase {}

class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}

void main() {
  late AuthBloc authBloc;
  late MockSignInUseCase mockSignIn;
  late MockSignUpUseCase mockSignUp;
  late MockSignOutUseCase mockSignOut;
  late MockGetCurrentUserUseCase mockGetCurrentUser;

  final tUser = UserEntity(
    id: '1',
    email: 'test@example.com',
    displayName: 'Test User',
    createdAt: DateTime(2024),
  );

  setUpAll(() {
    registerFallbackValue(
      const SignInParams(email: '', password: ''),
    );
    registerFallbackValue(
      const SignUpParams(email: '', password: '', displayName: ''),
    );
  });

  setUp(() {
    mockSignIn = MockSignInUseCase();
    mockSignUp = MockSignUpUseCase();
    mockSignOut = MockSignOutUseCase();
    mockGetCurrentUser = MockGetCurrentUserUseCase();

    authBloc = AuthBloc(
      signInUseCase: mockSignIn,
      signUpUseCase: mockSignUp,
      signOutUseCase: mockSignOut,
      getCurrentUserUseCase: mockGetCurrentUser,
    );
  });

  tearDown(() => authBloc.close());

  group('AuthCheckRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] when user exists',
      build: () {
        when(() => mockGetCurrentUser()).thenAnswer((_) async => Right(tUser));
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [AuthLoading(), AuthAuthenticated(user: tUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthUnauthenticated] when no user',
      build: () {
        when(() => mockGetCurrentUser())
            .thenAnswer((_) async => const Right(null));
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [AuthLoading(), AuthUnauthenticated()],
    );
  });

  group('AuthSignInRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthAuthenticated] on successful sign in',
      build: () {
        when(() => mockSignIn(any())).thenAnswer((_) async => Right(tUser));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const AuthSignInRequested(
          email: 'test@example.com',
          password: 'password123',
        ),
      ),
      expect: () => [AuthLoading(), AuthAuthenticated(user: tUser)],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] on failed sign in',
      build: () {
        when(() => mockSignIn(any())).thenAnswer(
          (_) async => const Left(AuthFailure(message: 'Invalid credentials')),
        );
        return authBloc;
      },
      act: (bloc) => bloc.add(
        const AuthSignInRequested(
          email: 'test@example.com',
          password: 'wrong',
        ),
      ),
      expect: () =>
          [AuthLoading(), const AuthError(message: 'Invalid credentials')],
    );
  });
}
