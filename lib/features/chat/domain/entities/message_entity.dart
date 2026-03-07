import 'package:equatable/equatable.dart';

enum MessageType { text, image, file, system }

class MessageEntity extends Equatable {
  final String id;
  final String roomId;
  final String senderId;
  final String senderName;
  final String? senderPhotoUrl;
  final String content;
  final MessageType type;
  final DateTime createdAt;
  final bool isRead;

  const MessageEntity({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    this.senderPhotoUrl,
    required this.content,
    this.type = MessageType.text,
    required this.createdAt,
    this.isRead = false,
  });

  @override
  List<Object?> get props => [id, roomId, senderId, content, createdAt];
}
