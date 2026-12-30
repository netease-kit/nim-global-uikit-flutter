// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:nim_core_v2/nim_core.dart';

import 'message_mapper.dart';
import 'models.dart';

/// Loads media and document messages of one conversation.
abstract interface class ChatContentRepository {
  /// Loads photo and video messages, newest first.
  Future<ChatMessagePage> loadMediaMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  });

  /// Loads file messages, newest first.
  Future<ChatMessagePage> loadDocumentMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  });
}

/// NIM-backed [ChatContentRepository].
class NimChatContentRepository implements ChatContentRepository {
  NimChatContentRepository({
    MessageService? messageService,
  }) : _messageService = messageService;

  final MessageService? _messageService;

  MessageService get _service =>
      _messageService ?? NimCore.instance.messageService;

  // NIMMessageListOption.messageTypes uses the NIM V2 message type codes.
  static const _mediaMessageTypes = <int>[1, 3]; // image, video
  static const _documentMessageTypes = <int>[6]; // file

  @override
  Future<ChatMessagePage> loadMediaMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) {
    return _loadByTypes(
      conversationId: conversationId,
      messageTypes: _mediaMessageTypes,
      limit: limit,
      anchor: anchor,
    );
  }

  @override
  Future<ChatMessagePage> loadDocumentMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) {
    return _loadByTypes(
      conversationId: conversationId,
      messageTypes: _documentMessageTypes,
      limit: limit,
      anchor: anchor,
    );
  }

  Future<ChatMessagePage> _loadByTypes({
    required String conversationId,
    required List<int> messageTypes,
    required int limit,
    ChatMessageAnchor? anchor,
  }) async {
    final option = NIMMessageListOption(
      conversationId: conversationId,
      messageTypes: messageTypes,
      limit: limit,
      direction: NIMQueryDirection.desc,
    );
    if (anchor?.messageId != null) {
      final messages = await _messagesById(anchor!.messageId!);
      if (messages.isNotEmpty) {
        option.anchorMessage = messages.first;
      } else if (anchor.timestamp != null) {
        option.beginTime = anchor.timestamp;
      }
    } else if (anchor?.timestamp != null) {
      option.beginTime = anchor!.timestamp;
    }
    final result = await _service.getMessageList(option: option);
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    final raw = result.data!;
    final messages = raw
        .map((message) => ChatMessageMapper.fromNim(message))
        .toList(growable: false);
    return ChatMessagePage(
      messages: messages,
      hasMore: messages.length >= limit,
      nextAnchor: messages.isEmpty
          ? null
          : ChatMessageAnchor(
              messageId: messages.last.id,
              timestamp: messages.last.timestamp.millisecondsSinceEpoch,
            ),
    );
  }

  Future<List<NIMMessage>> _messagesById(String id) async {
    final local = await _service.getMessageListByIds(messageClientIds: [id]);
    if (local.isSuccess && local.data?.isNotEmpty == true) {
      return local.data!;
    }
    try {
      final remote = await _service.getMessageListByRefers(
        messageRefers: [NIMMessageRefer(messageServerId: id)],
      );
      if (remote.isSuccess && remote.data != null) {
        return remote.data!;
      }
    } catch (_) {
      // Keep the timestamp fallback when the anchor cannot be resolved.
    }
    return const <NIMMessage>[];
  }
}
