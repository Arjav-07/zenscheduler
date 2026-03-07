import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/presentation/pages/chat_rooms_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/tasks/presentation/pages/create_task_page.dart';
import '../../features/tasks/presentation/pages/task_detail_page.dart';
import '../../features/tasks/presentation/pages/tasks_page.dart';

class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authState = context.read<AuthBloc>().state;
      final isOnAuthPage = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final isSplash = state.matchedLocation == '/splash';

      if (authState is AuthUnauthenticated &&
          !isOnAuthPage &&
          !isSplash) {
        return '/login';
      }
      if (authState is AuthAuthenticated && isOnAuthPage) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
          path: '/splash',
          builder: (context, state) => const SplashPage()),
      GoRoute(
          path: '/login',
          builder: (context, state) => const LoginPage()),
      GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterPage()),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => HomePage(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TasksPage()),
            routes: [
              GoRoute(
                path: 'task/:taskId',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => TaskDetailPage(
                    taskId: state.pathParameters['taskId']!),
              ),
              GoRoute(
                path: 'create-task',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => const CreateTaskPage(),
              ),
            ],
          ),
          GoRoute(
            path: '/chat',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ChatRoomsPage()),
            routes: [
              GoRoute(
                path: ':roomId',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => ChatPage(
                  roomId: state.pathParameters['roomId']!,
                  roomName:
                      state.uri.queryParameters['name'] ?? 'Chat',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfilePage()),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline,
                size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}