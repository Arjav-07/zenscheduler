import 'package:equatable/equatable.dart';

class ChatRoomEntity extends Equatable {
  final String id;
  final String name;
  final String? taskId;
  final List<String> memberIds;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;

  const ChatRoomEntity({
    required this.id,
    required this.name,
    this.taskId,
    required this.memberIds,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
  });

  @override
  List<Object?> get props => [id, name, memberIds, lastMessageAt];
}