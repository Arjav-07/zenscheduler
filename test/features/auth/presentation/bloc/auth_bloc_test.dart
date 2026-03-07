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

  setUp(() {
    mockSignIn = MockSignInUseCase();
    mockSignUp = MockSignUpUseCase();
    mockSignOut = MockSignOutUseCase();
    mockGetCurrentUser = MockGetCurrentUserUseCase();
    registerFallbackValue(const SignInParams(email: '', password: ''));
    registerFallbackValue(const SignUpParams(email: '', password: '', displayName: ''));
  });

  AuthBloc buildBloc() => AuthBloc(
        signInUseCase: mockSignIn,
        signUpUseCase: mockSignUp,
        signOutUseCase: mockSignOut,
        getCurrentUserUseCase: mockGetCurrentUser,
      );

  test('initial state is AuthInitial', () {
    final bloc = buildBloc();
    expect(bloc.state, isA<AuthInitial>());
    bloc.close();
  });

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthAuthenticated] when AuthCheckRequested and user exists',
    build: () {
      when(() => mockGetCurrentUser()).thenAnswer((_) async => Right(tUser));
      return buildBloc();
    },
    act: (b) => b.add(AuthCheckRequested()),
    expect: () => [isA<AuthLoading>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthUnauthenticated] when AuthCheckRequested and no user',
    build: () {
      when(() => mockGetCurrentUser()).thenAnswer((_) async => const Right(null));
      return buildBloc();
    },
    act: (b) => b.add(AuthCheckRequested()),
    expect: () => [isA<AuthLoading>(), isA<AuthUnauthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthAuthenticated] when sign in succeeds',
    build: () {
      when(() => mockSignIn(any())).thenAnswer((_) async => Right(tUser));
      return buildBloc();
    },
    act: (b) => b.add(const AuthSignInRequested(email: 'test@example.com', password: 'pass')),
    expect: () => [isA<AuthLoading>(), isA<AuthAuthenticated>()],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [AuthLoading, AuthError] when sign in fails',
    build: () {
      when(() => mockSignIn(any())).thenAnswer((_) async => const Left(AuthFailure()));
      return buildBloc();
    },
    act: (b) => b.add(const AuthSignInRequested(email: 'test@example.com', password: 'wrong')),
    expect: () => [isA<AuthLoading>(), isA<AuthError>()],
  );
}
