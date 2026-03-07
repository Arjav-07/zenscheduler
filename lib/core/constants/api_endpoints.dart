class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.zenscheduler.dev/v1';

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refreshToken = '/auth/refresh';

  // Tasks
  static const String tasks = '/tasks';
  static String taskById(String id) => '/tasks/$id';

  // Chat
  static const String chatRooms = '/chat/rooms';
  static String chatMessages(String roomId) => '/chat/rooms/$roomId/messages';

  // Users
  static const String users = '/users';
  static String userById(String id) => '/users/$id';
}