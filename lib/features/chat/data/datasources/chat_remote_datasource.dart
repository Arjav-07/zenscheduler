import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/message_entity.dart';
import '../models/chat_room_model.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<List<ChatRoomModel>> getChatRooms();
  Stream<List<MessageModel>> watchMessages(String roomId);
  Future<MessageModel> sendMessage(
      {required String roomId,
      required String content,
      MessageType type});
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth firebaseAuth;
  ChatRemoteDataSourceImpl(
      {required this.firestore, required this.firebaseAuth});

  @override
  Future<List<ChatRoomModel>> getChatRooms() async {
    try {
      final uid = firebaseAuth.currentUser?.uid;
      if (uid == null) {
        throw const AuthException(message: 'Not authenticated');
      }
      final snap = await firestore
          .collection('chatRooms')
          .where('memberIds', arrayContains: uid)
          .orderBy('lastMessageAt', descending: true)
          .get();
      return snap.docs
          .map((d) => ChatRoomModel.fromJson(d.data()))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Stream<List<MessageModel>> watchMessages(String roomId) {
    return firestore
        .collection('chatRooms')
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => MessageModel.fromJson(d.data())).toList());
  }

  @override
  Future<MessageModel> sendMessage({
    required String roomId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        throw const AuthException(message: 'Not authenticated');
      }
      final id = const Uuid().v4();
      final msg = MessageModel(
        id: id,
        roomId: roomId,
        senderId: user.uid,
        senderName: user.displayName ?? 'Unknown',
        senderPhotoUrl: user.photoURL,
        content: content,
        type: type,
        createdAt: DateTime.now(),
      );
      await firestore
          .collection('chatRooms')
          .doc(roomId)
          .collection('messages')
          .doc(id)
          .set(msg.toJson());
      await firestore.collection('chatRooms').doc(roomId).update({
        'lastMessage': content,
        'lastMessageAt': DateTime.now().toIso8601String(),
      });
      return msg;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}