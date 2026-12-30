// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Reads message read receipts.
abstract interface class ChatReadReceiptRepository {
  Future<ChatReadReceipt> p2pReceipt(String messageId);

  Future<ChatReadReceipt> teamReceipt(String messageId);

  /// The peer's latest read position in [conversationId], in milliseconds since
  /// epoch, or null when the peer has not read anything yet.
  Future<int?> p2pReadTimestamp(String conversationId);

  /// Reports that the current user has read one direct-chat message, so the
  /// peer's outgoing bubble can turn its check green.
  Future<void> markP2PRead(String messageId);

  /// Reports that the current user has read the given group messages, so their
  /// senders can show "read by N".
  Future<void> markTeamRead(List<String> messageIds);

  /// Emits whenever the peer reports a new read position in a direct chat.
  Stream<ChatP2PReadReceipt> get p2pChanges;

  Stream<ChatReadReceipt> get changes;
}

/// Optional capability for repositories that can return the read/unread
/// member lists of one group message.
abstract interface class ChatTeamMessageReceiptDetailRepository {
  Future<ChatTeamMessageReceiptDetail> teamReceiptDetail(String messageId);
}

/// NIM-backed [ChatReadReceiptRepository].
class NimChatReadReceiptRepository
    implements
        ChatReadReceiptRepository,
        ChatTeamMessageReceiptDetailRepository {
  NimChatReadReceiptRepository({MessageService? messageService})
      : _service = messageService ?? NimCore.instance.messageService {
    _subscriptions.add(
      _service.onReceiveTeamMessageReadReceipts.listen((receipts) {
        for (final receipt in receipts) {
          final id = receipt.messageClientId;
          if (id == null) {
            continue;
          }
          final readCount = receipt.readCount ?? 0;
          final unreadCount = receipt.unreadCount ?? 0;
          // Ignore an empty update so it cannot overwrite a loaded receipt
          // with a 0/0 value that would look like a dead read mark.
          if (readCount + unreadCount <= 0) {
            continue;
          }
          _changes.add(
            ChatReadReceipt(
              messageId: id,
              readCount: readCount,
              totalCount: readCount + unreadCount,
            ),
          );
        }
      }),
    );
    _subscriptions.add(
      _service.onReceiveP2PMessageReadReceipts.listen((receipts) {
        for (final receipt in receipts) {
          final conversationId = receipt.conversationId;
          final timestamp = receipt.timestamp;
          if (conversationId == null || timestamp == null) {
            continue;
          }
          _p2pChanges.add(
            ChatP2PReadReceipt(
              conversationId: conversationId,
              timestamp: timestamp,
            ),
          );
        }
      }),
    );
  }

  final MessageService _service;
  final _changes = StreamController<ChatReadReceipt>.broadcast();
  final _p2pChanges = StreamController<ChatP2PReadReceipt>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Future<ChatReadReceipt> p2pReceipt(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.isPeerRead(message: message);
    final read = _unwrap(result);
    return ChatReadReceipt(
      messageId: messageId,
      readCount: read ? 1 : 0,
      totalCount: 1,
    );
  }

  @override
  Future<ChatReadReceipt> teamReceipt(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.getTeamMessageReceipts(
      messages: [message],
    );
    final receipts = _unwrap(result);
    if (receipts.isEmpty) {
      return ChatReadReceipt(
        messageId: messageId,
        readCount: 0,
        totalCount: 0,
      );
    }
    final receipt = receipts.first;
    return ChatReadReceipt(
      messageId: messageId,
      readCount: receipt.readCount ?? 0,
      totalCount: (receipt.readCount ?? 0) + (receipt.unreadCount ?? 0),
    );
  }

  @override
  Future<ChatTeamMessageReceiptDetail> teamReceiptDetail(
    String messageId,
  ) async {
    final message = await _messageById(messageId);
    final result = await _service.getTeamMessageReceiptDetail(
      message: message,
    );
    final detail = _unwrap(result);
    final read = List<String>.unmodifiable(
      detail.readAccountList ?? const <String>[],
    );
    final unread = List<String>.unmodifiable(
      detail.unreadAccountList ?? const <String>[],
    );
    final receipt = detail.readReceipt;
    return ChatTeamMessageReceiptDetail(
      messageId: messageId,
      readAccountIds: read,
      unreadAccountIds: unread,
      readCount: receipt?.readCount ?? read.length,
      unreadCount: receipt?.unreadCount ?? unread.length,
    );
  }

  @override
  Future<int?> p2pReadTimestamp(String conversationId) async {
    final result = await _service.getP2PMessageReceipt(
      conversationId: conversationId,
    );
    if (!result.isSuccess || result.data == null) {
      return null;
    }
    return result.data!.timestamp;
  }

  @override
  Future<void> markP2PRead(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.sendP2PMessageReceipt(message: message);
    if (!result.isSuccess) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
  }

  @override
  Future<void> markTeamRead(List<String> messageIds) async {
    if (messageIds.isEmpty) {
      return;
    }
    final result = await _service.getMessageListByIds(
      messageClientIds: messageIds,
    );
    final messages = _unwrap(result);
    if (messages.isEmpty) {
      return;
    }
    final sent = await _service.sendTeamMessageReceipts(messages: messages);
    if (!sent.isSuccess) {
      throw ChatException(sent.code, sent.errorDetails ?? 'NIM error');
    }
  }

  @override
  Stream<ChatP2PReadReceipt> get p2pChanges => _p2pChanges.stream;

  @override
  Stream<ChatReadReceipt> get changes => _changes.stream;

  Future<NIMMessage> _messageById(String id) async {
    final result = await _service.getMessageListByIds(messageClientIds: [id]);
    final messages = _unwrap(result);
    if (messages.isEmpty) {
      throw ChatException(-1, 'Message $id not found');
    }
    return messages.first;
  }

  T _unwrap<T>(NIMResult<T> result) {
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    return result.data as T;
  }
}
