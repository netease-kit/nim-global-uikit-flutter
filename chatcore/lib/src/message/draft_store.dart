// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import '../storage.dart';
import 'models.dart';

/// A locally stored chat draft.
class ChatDraft {
  const ChatDraft({required this.text, this.mentions = const []});

  final String text;

  /// The @-mention tokens kept with the draft, so a restored draft still sends
  /// the `yxAitMsg` payload.
  final List<ChatMessageMention> mentions;

  bool get isEmpty => text.trim().isEmpty;
}

/// Reads and writes chat drafts.
abstract interface class ChatDraftStore {
  Future<ChatDraft?> read(String conversationId);

  Future<void> write(String conversationId, ChatDraft draft);

  Future<void> clear(String conversationId);
}

/// Key-value backed [ChatDraftStore].
class KeyValueChatDraftStore implements ChatDraftStore {
  KeyValueChatDraftStore(this._store);

  final UIKitKeyValueStore? _store;
  final _memory = <String, ChatDraft>{};

  String _key(String conversationId) => 'chat_draft_$conversationId';

  @override
  Future<ChatDraft?> read(String conversationId) async {
    final store = _store;
    if (store == null) {
      return _memory[conversationId];
    }
    final value = await store.read(_key(conversationId));
    if (value is! String || value.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(value);
      if (json is! Map<String, dynamic>) {
        return null;
      }
      return ChatDraft(
        text: json['text'] as String? ?? '',
        mentions: (json['mentions'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ChatMessageMention.fromJson)
            .whereType<ChatMessageMention>()
            .toList(growable: false),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(String conversationId, ChatDraft draft) async {
    if (draft.isEmpty) {
      await clear(conversationId);
      return;
    }
    if (_store == null) {
      _memory[conversationId] = draft;
      return;
    }
    await _store.write(
      _key(conversationId),
      jsonEncode(<String, dynamic>{
        'text': draft.text,
        'mentions': draft.mentions
            .map((mention) => mention.toJson())
            .toList(growable: false),
      }),
    );
  }

  @override
  Future<void> clear(String conversationId) async {
    _memory.remove(conversationId);
    final store = _store;
    if (store != null) {
      await store.write(_key(conversationId), null);
    }
  }
}
