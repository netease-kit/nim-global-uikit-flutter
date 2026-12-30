// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:nim_core_v2/nim_core.dart';

import 'message_mapper.dart';
import 'models.dart';

/// The backend that produced one search page.
enum ChatSearchSource { local, cloud }

/// One page of conversation messages returned by a search.
class ChatSearchResultPage {
  const ChatSearchResultPage({
    required this.messages,
    required this.hasMore,
    required this.source,
    this.nextPageToken = '',
  });

  final List<ChatMessage> messages;
  final bool hasMore;
  final String nextPageToken;
  final ChatSearchSource source;
}

/// Searches messages of one conversation, optionally filtered by message type.
abstract interface class MessageSearchRepository {
  Future<ChatSearchResultPage> search({
    required String conversationId,
    required String keyword,
    Set<ChatMessageType> types = const <ChatMessageType>{},
    String pageToken = '',
    int limit = 50,
    ChatSearchSource? source,
  });
}

/// NIM-backed [MessageSearchRepository].
///
/// The local index is tried first. When the first page is empty it falls back
/// to the cloud index; later pages stay on the source that returned the
/// previous page so the page token remains valid.
class NimMessageSearchRepository implements MessageSearchRepository {
  NimMessageSearchRepository({MessageService? messageService})
      : _service = messageService ?? NimCore.instance.messageService;

  final MessageService _service;

  @override
  Future<ChatSearchResultPage> search({
    required String conversationId,
    required String keyword,
    Set<ChatMessageType> types = const <ChatMessageType>{},
    String pageToken = '',
    int limit = 50,
    ChatSearchSource? source,
  }) async {
    final trimmed = keyword.trim();
    final params = NIMMessageSearchExParams(
      conversationId: conversationId,
      keywordList: trimmed.isEmpty ? null : [trimmed],
      messageTypes: types.isEmpty
          ? null
          : types
              .map(_nimType)
              .whereType<NIMMessageType>()
              .toList(growable: false),
      pageToken: pageToken.isEmpty ? null : pageToken,
      limit: limit.clamp(1, 100),
      direction: NIMSearchDirection.V2NIM_SEARCH_DIRECTION_BACKWARD,
    );
    if (source == ChatSearchSource.local) {
      return _searchLocal(conversationId, params);
    }
    if (source == ChatSearchSource.cloud) {
      return _searchCloud(conversationId, params);
    }
    ChatSearchResultPage? local;
    try {
      local = await _searchLocal(conversationId, params);
    } catch (_) {
      // Try the cloud index when the local search is unavailable.
    }
    if (local != null && (local.messages.isNotEmpty || local.hasMore)) {
      return local;
    }
    try {
      return await _searchCloud(conversationId, params);
    } catch (_) {
      if (local != null) {
        return local;
      }
      rethrow;
    }
  }

  Future<ChatSearchResultPage> _searchLocal(
    String conversationId,
    NIMMessageSearchExParams params,
  ) async {
    final result = await _service.searchLocalMessages(params);
    return _map(result, conversationId, ChatSearchSource.local);
  }

  Future<ChatSearchResultPage> _searchCloud(
    String conversationId,
    NIMMessageSearchExParams params,
  ) async {
    final result = await _service.searchCloudMessagesEx(params);
    return _map(result, conversationId, ChatSearchSource.cloud);
  }

  ChatSearchResultPage _map(
    NIMResult<NIMMessageSearchResult> result,
    String conversationId,
    ChatSearchSource source,
  ) {
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    final data = result.data!;
    final messages = <ChatMessage>[];
    final seen = <String>{};
    for (final item in data.items ?? const <NIMMessageSearchItem>[]) {
      for (final message in item.messages ?? const <NIMMessage>[]) {
        final mapped = ChatMessageMapper.fromNim(message);
        if (mapped.conversationId.isNotEmpty &&
            mapped.conversationId != conversationId) {
          continue;
        }
        if (!seen.add(mapped.id)) {
          continue;
        }
        messages.add(mapped);
      }
    }
    return ChatSearchResultPage(
      messages: messages,
      hasMore: data.hasMore,
      nextPageToken: data.nextPageToken ?? '',
      source: source,
    );
  }

  NIMMessageType? _nimType(ChatMessageType type) {
    switch (type) {
      case ChatMessageType.text:
        return NIMMessageType.text;
      case ChatMessageType.image:
        return NIMMessageType.image;
      case ChatMessageType.audio:
        return NIMMessageType.audio;
      case ChatMessageType.video:
        return NIMMessageType.video;
      case ChatMessageType.file:
        return NIMMessageType.file;
      case ChatMessageType.notification:
        return NIMMessageType.notification;
      case ChatMessageType.tip:
        return NIMMessageType.tip;
      case ChatMessageType.call:
        return NIMMessageType.avChat;
      case ChatMessageType.custom:
      case ChatMessageType.mergedForward:
      case ChatMessageType.sticker:
        return NIMMessageType.custom;
      case ChatMessageType.unknown:
        return null;
    }
  }
}
