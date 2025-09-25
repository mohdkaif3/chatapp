import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/entities/chat_entity.dart';
import '../models/message_model.dart';
import '../models/chat_model.dart';

abstract class ChatRemoteDataSource {
  Stream<List<ChatEntity>> getChats(String userId);
  Stream<List<MessageEntity>> getMessages(String chatId);
  Future<void> sendMessage(MessageEntity message);
  Future<void> createChat(ChatEntity chat);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final FirebaseFirestore _firestore;

  ChatRemoteDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  @override
  Stream<List<ChatEntity>> getChats(String userId) {
    try {
      return _firestore
          .collection('chats')
          .where('participantIds', arrayContains: userId)
          .orderBy('lastMessageTime', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
          .map((doc) => ChatModel.fromFirestore(doc).toEntity())
          .toList());
    } catch (e) {
      // Fallback without ordering if index isn't ready
      if (e.toString().contains('index')) {
        return _firestore
            .collection('chats')
            .where('participantIds', arrayContains: userId)
            .snapshots()
            .map((snapshot) {
          final chats = snapshot.docs
              .map((doc) => ChatModel.fromFirestore(doc).toEntity())
              .toList();
          chats.sort((a, b) => (b.lastMessageTime ?? DateTime(0))
              .compareTo(a.lastMessageTime ?? DateTime(0)));
          return chats;
        });
      }
      rethrow;
    }
  }

  @override
  Stream<List<MessageEntity>> getMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')  // Use subcollection
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => MessageModel.fromFirestore(doc).toEntity())
        .toList());
  }

  @override
  Future<void> sendMessage(MessageEntity message) async {
    final messageModel = MessageModel.fromEntity(message);
    final batch = _firestore.batch();

    // Add to subcollection
    final messageRef = _firestore
        .collection('chats')
        .doc(message.chatId)
        .collection('messages')
        .doc(message.id);
    batch.set(messageRef, messageModel.toMap());

    // Update chat's last message
    final chatRef = _firestore.collection('chats').doc(message.chatId);
    batch.update(chatRef, {
      'lastMessage': message.text,
      'lastMessageTime': Timestamp.fromDate(message.timestamp),
      'lastMessageSenderId': message.senderId,
    });

    await batch.commit();
  }

  @override
  Future<void> createChat(ChatEntity chat) async {
    final chatModel = ChatModel.fromEntity(chat);
    await _firestore.collection('chats').doc(chat.id).set(chatModel.toMap());
  }
}