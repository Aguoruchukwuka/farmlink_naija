// lib/core/providers/messages_provider.dart

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../database/database_helper.dart';
import '../models/models.dart';

class ThreadSummary {
  final String threadId;
  final String? listingId;
  final String? listingCrop;
  final String otherUserId;
  final String otherUserName;
  final String lastBody;
  final DateTime lastCreatedAt;
  final int unreadCount;

  ThreadSummary({
    required this.threadId,
    this.listingId,
    this.listingCrop,
    required this.otherUserId,
    required this.otherUserName,
    required this.lastBody,
    required this.lastCreatedAt,
    required this.unreadCount,
  });
}

class MessagesProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<ThreadSummary> _threads = [];
  List<MessageModel> _activeThread = [];
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<ThreadSummary> get threads => _threads;
  List<MessageModel> get activeThread => _activeThread;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadThreads(String currentUserId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final rows = await _db.getThreadsForUser(currentUserId);
      _threads = rows.map((r) {
        final senderId   = r['sender_id']   as String? ?? '';
        final receiverId = r['receiver_id'] as String? ?? '';
        final otherIsSender = senderId != currentUserId;
        return ThreadSummary(
          threadId:      r['thread_id'] as String? ?? '',
          listingId:     r['listing_id'] as String?,
          listingCrop:   r['listing_crop'] as String?,
          otherUserId:   otherIsSender ? senderId : receiverId,
          otherUserName: otherIsSender
              ? (r['sender_name'] as String? ?? '')
              : (r['receiver_name'] as String? ?? ''),
          lastBody:      r['last_body'] as String? ?? '',
          lastCreatedAt: DateTime.tryParse(
                  r['last_created_at'] as String? ?? '') ??
              DateTime.now(),
          unreadCount:   (r['unread_count'] as num?)?.toInt() ?? 0,
        );
      }).toList();
      await refreshUnreadCount(currentUserId);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('MessagesProvider.loadThreads error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> openThread(String threadId, String currentUserId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final rows = await _db.getMessagesInThread(threadId);
      _activeThread = rows.map((m) => MessageModel.fromJson(m)).toList();
      // Mark messages addressed to the current user as read
      await _db.markThreadAsRead(threadId, currentUserId);
      await refreshUnreadCount(currentUserId);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('MessagesProvider.openThread error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshUnreadCount(String userId) async {
    try {
      _unreadCount = await _db.getUnreadMessageCount(userId);
      notifyListeners();
    } catch (e) {
      debugPrint('MessagesProvider.refreshUnreadCount error: $e');
    }
  }

  Future<bool> sendMessage({
    required String senderId,
    required String senderName,
    required String receiverId,
    required String receiverName,
    required String body,
    String? listingId,
    String? listingCrop,
  }) async {
    try {
      final threadId = (listingId != null && listingId.isNotEmpty)
          ? MessageModel.buildThreadId(senderId, receiverId, listingId)
          : MessageModel.buildThreadId(senderId, receiverId, 'general');

      final msg = MessageModel(
        id:           const Uuid().v4(),
        threadId:     threadId,
        senderId:     senderId,
        senderName:   senderName,
        receiverId:   receiverId,
        receiverName: receiverName,
        listingId:    listingId,
        listingCrop:  listingCrop,
        body:         body,
        createdAt:    DateTime.now(),
        isRead:       false,
        isSynced:     0,
      );

      await _db.insertMessage(msg.toJson());
      _activeThread.add(msg);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to send message.';
      debugPrint('MessagesProvider.sendMessage error: $e');
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
