// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

/// One sender/content preview in a merged-forward payload.
class ChatMergedForwardAbstract {
  const ChatMergedForwardAbstract({
    required this.senderName,
    required this.content,
    this.accountId,
  });

  final String senderName;
  final String content;
  final String? accountId;
}

/// The payload fields that can be rendered without downloading the source file.
///
/// The overseas implementation historically used `{messageIds: [...]}` while
/// the domestic client wraps its data under `data` and stores `abstracts`.
/// Keeping the parser tolerant lets either payload open the same detail page.
class ChatMergedForwardData {
  const ChatMergedForwardData({
    this.messageIds = const <String>[],
    this.sourceName,
    this.depth = 0,
    this.abstracts = const <ChatMergedForwardAbstract>[],
  });

  final List<String> messageIds;
  final String? sourceName;
  final int depth;
  final List<ChatMergedForwardAbstract> abstracts;

  static ChatMergedForwardData fromRaw(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const ChatMergedForwardData();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const ChatMergedForwardData();
      }
      final root = decoded.cast<String, dynamic>();
      final nested = root['data'];
      final data = nested is Map
          ? nested.cast<String, dynamic>()
          : const <String, dynamic>{};
      final ids = <String>[];
      void addIds(Object? value) {
        if (value is List) {
          for (final id in value) {
            if (id is String && id.isNotEmpty && !ids.contains(id)) {
              ids.add(id);
            }
          }
        }
      }

      addIds(root['messageIds']);
      addIds(data['messageIds']);

      final sourceName =
          _string(data['sessionName']) ?? _string(root['sessionName']);
      final directDepth = root['depth'];
      final nestedDepth = data['depth'];
      final depth = directDepth is num
          ? directDepth.toInt()
          : nestedDepth is num
              ? nestedDepth.toInt()
              : 0;
      final rawAbstracts = data['abstracts'] ?? root['abstracts'];
      final abstracts = <ChatMergedForwardAbstract>[];
      if (rawAbstracts is List) {
        for (final item in rawAbstracts) {
          if (item is! Map) continue;
          final value = item.cast<String, dynamic>();
          final sender = _string(value['senderNick']) ??
              _string(value['senderName']) ??
              _string(value['userAccId']) ??
              '';
          final content = _string(value['content']) ?? '';
          if (sender.isNotEmpty || content.isNotEmpty) {
            abstracts.add(
              ChatMergedForwardAbstract(
                senderName: sender,
                content: content,
                accountId: _string(value['userAccId']),
              ),
            );
          }
        }
      }
      return ChatMergedForwardData(
        messageIds: List.unmodifiable(ids),
        sourceName: sourceName,
        depth: depth,
        abstracts: List.unmodifiable(abstracts),
      );
    } catch (_) {
      return const ChatMergedForwardData();
    }
  }

  static String? _string(Object? value) {
    if (value is! String || value.trim().isEmpty) return null;
    return value;
  }
}
