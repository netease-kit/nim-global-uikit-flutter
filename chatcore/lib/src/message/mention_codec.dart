// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import 'models.dart';

/// Reads and writes the NIM `yxAitMsg` mention payload.
///
/// NIM stores one block per mentioned account:
///
/// ```json
/// {
///   "yxAitMsg": {
///     "accountId": {
///       "text": "@Alice ",
///       "segments": [{"start": 0, "end": 6, "broken": false}]
///     }
///   }
/// }
/// ```
///
/// `start` is the offset of the `@`, `end` is the *inclusive* end offset of
/// the token (the domestic client sends `start + text.length - 1`), and the
/// block `text` normally includes the trailing separator space. The parser
/// accepts both that layout and an exclusive `end`.
abstract final class ChatMentionCodec {
  /// Extracts mentions from [serverExtension] for the message [text].
  static List<ChatMessageMention> fromServerExtension(
    String? serverExtension,
    String? text,
  ) {
    if (serverExtension == null || serverExtension.isEmpty) {
      return const <ChatMessageMention>[];
    }
    try {
      final decoded = jsonDecode(serverExtension);
      if (decoded is! Map) {
        return const <ChatMessageMention>[];
      }
      final payload = decoded['yxAitMsg'];
      if (payload is! Map) {
        return const <ChatMessageMention>[];
      }
      final messageText = text ?? '';
      if (messageText.isEmpty) {
        return const <ChatMessageMention>[];
      }
      final mentions = <ChatMessageMention>[];
      for (final entry in payload.entries) {
        final accountId = entry.key;
        final value = entry.value;
        if (accountId is! String || accountId.isEmpty || value is! Map) {
          continue;
        }
        final blockText =
            value['text'] is String ? value['text'] as String : '';
        final token = blockText.trimRight();
        final segments = value['segments'];
        if (segments is! List) {
          continue;
        }
        for (final segment in segments) {
          if (segment is! Map) {
            continue;
          }
          final start = segment['start'];
          final end = segment['end'];
          if (start is! int || end is! int) {
            continue;
          }
          if (start < 0 || start >= messageText.length) {
            continue;
          }
          final resolved = _resolveEnd(
            messageText: messageText,
            start: start,
            inclusiveEnd: end,
            token: token,
          );
          if (resolved == null) {
            continue;
          }
          final actual = messageText.substring(start, resolved).trimRight();
          if (actual.isEmpty || !actual.startsWith('@')) {
            continue;
          }
          mentions.add(
            ChatMessageMention(
              accountId: accountId,
              text: actual,
              start: start,
              end: start + actual.length,
              isAll: accountId == mentionAllAccountId,
            ),
          );
        }
      }
      mentions.sort((a, b) => a.start.compareTo(b.start));
      return mentions;
    } catch (_) {
      return const <ChatMessageMention>[];
    }
  }

  /// Builds the `serverExtension` value for [mentions] in [text].
  ///
  /// Returns null when there is nothing to persist, so a plain text message is
  /// sent unchanged.
  static String? toServerExtension(
    String text,
    List<ChatMessageMention> mentions,
  ) {
    if (text.isEmpty || mentions.isEmpty) {
      return null;
    }
    final blocks = <String, Map<String, dynamic>>{};
    for (final mention in mentions) {
      if (mention.accountId.isEmpty) {
        continue;
      }
      if (mention.start < 0 ||
          mention.start >= text.length ||
          mention.end <= mention.start) {
        continue;
      }
      final end = mention.end > text.length ? text.length : mention.end;
      final token = text.substring(mention.start, end).trimRight();
      if (token.isEmpty || !token.startsWith('@')) {
        continue;
      }
      // Domestic clients advance past `end` instead of `end + 1`, so the token
      // must end with the separator space or they duplicate its last glyph.
      final blockText = '$token ';
      final block = blocks.putIfAbsent(
        mention.accountId,
        () => <String, dynamic>{
          'text': blockText,
          'segments': <Map<String, dynamic>>[],
        },
      );
      block['text'] = blockText;
      (block['segments'] as List<Map<String, dynamic>>).add(
        <String, dynamic>{
          'start': mention.start,
          // Domestic clients read the end as inclusive.
          'end': mention.start + blockText.length - 1,
          'broken': false,
        },
      );
    }
    if (blocks.isEmpty) {
      return null;
    }
    return jsonEncode(<String, dynamic>{'yxAitMsg': blocks});
  }

  /// Clamps [mentions] to the bounds of [text].
  static List<ChatMessageMention> normalize(
    List<ChatMessageMention> mentions,
    String text,
  ) {
    final result = <ChatMessageMention>[];
    for (final mention in mentions) {
      if (mention.start < 0 || mention.start >= text.length) {
        continue;
      }
      final end = mention.end > text.length ? text.length : mention.end;
      if (end <= mention.start) {
        continue;
      }
      final token = text.substring(mention.start, end).trimRight();
      if (token.isEmpty) {
        continue;
      }
      result.add(
        ChatMessageMention(
          accountId: mention.accountId,
          text: token,
          start: mention.start,
          end: mention.start + token.length,
          isAll: mention.isAll,
        ),
      );
    }
    result.sort((a, b) => a.start.compareTo(b.start));
    return result;
  }

  static int? _resolveEnd({
    required String messageText,
    required int start,
    required int inclusiveEnd,
    required String token,
  }) {
    if (token.isNotEmpty &&
        start + token.length <= messageText.length &&
        messageText.substring(start, start + token.length) == token) {
      return start + token.length;
    }
    final exclusive = inclusiveEnd + 1;
    if (exclusive > start && exclusive <= messageText.length) {
      return exclusive;
    }
    // The trailing space may have been trimmed by the server.
    if (token.length > 1 && start + token.length - 1 <= messageText.length) {
      final shorter = token.substring(0, token.length - 1);
      if (start + shorter.length <= messageText.length &&
          messageText.substring(start, start + shorter.length) == shorter) {
        return start + shorter.length;
      }
    }
    return null;
  }
}
