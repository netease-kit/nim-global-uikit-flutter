// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/chatkit_localizations.dart';

/// A short text preview of one message for search and pinned-list cards.
String chatMessagePreviewText(
  ChatMessage message,
  ChatKitLocalizations localizations,
) {
  final text = message.text?.trim() ?? '';
  if (text.isNotEmpty) {
    return text;
  }
  switch (message.type) {
    case ChatMessageType.image:
      return localizations.imageMessage;
    case ChatMessageType.video:
      return localizations.video;
    case ChatMessageType.audio:
      return localizations.voiceMessage;
    case ChatMessageType.file:
      final name = message.attachment?.fileName?.trim() ?? '';
      return name.isNotEmpty ? name : localizations.file;
    case ChatMessageType.sticker:
      return localizations.stickerMessage;
    case ChatMessageType.call:
      return localizations.callMessage;
    case ChatMessageType.mergedForward:
      return localizations.forwardedMessages;
    case ChatMessageType.text:
    case ChatMessageType.notification:
    case ChatMessageType.tip:
    case ChatMessageType.custom:
    case ChatMessageType.unknown:
      return localizations.otherMessage;
  }
}

/// Narrows a long message around the first keyword hit so the hit stays
/// visible inside a one-line result row.
String chatMessageSearchSnippet(
  ChatMessage message,
  ChatKitLocalizations localizations,
  String keyword,
) {
  final text = chatMessagePreviewText(message, localizations);
  final trimmed = keyword.trim();
  if (trimmed.isEmpty) {
    return text;
  }
  final match =
      RegExp(RegExp.escape(trimmed), caseSensitive: false).firstMatch(text);
  if (match == null) {
    return text;
  }
  const before = 12;
  const after = 48;
  var start = match.start - before;
  if (start < 0) start = 0;
  var end = match.end + after;
  if (end > text.length) end = text.length;
  final prefix = start > 0 ? '…' : '';
  final suffix = end < text.length ? '…' : '';
  return '$prefix${text.substring(start, end)}$suffix';
}

/// Renders [text] with each occurrence of [keyword] in [highlightStyle].
Widget highlightedText(
  String text,
  String keyword, {
  required TextStyle style,
  required TextStyle highlightStyle,
  int? maxLines,
  TextOverflow overflow = TextOverflow.ellipsis,
}) {
  final trimmed = keyword.trim();
  final spans = <TextSpan>[];
  if (trimmed.isEmpty) {
    spans.add(TextSpan(text: text, style: style));
  } else {
    final matches = RegExp(RegExp.escape(trimmed), caseSensitive: false)
        .allMatches(text)
        .toList(growable: false);
    var cursor = 0;
    for (final match in matches) {
      if (match.start > cursor) {
        spans.add(TextSpan(
          text: text.substring(cursor, match.start),
          style: style,
        ));
      }
      spans.add(TextSpan(
        text: text.substring(match.start, match.end),
        style: highlightStyle,
      ));
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: style));
    }
  }
  return Text.rich(
    TextSpan(style: style, children: spans),
    maxLines: maxLines,
    overflow: overflow,
  );
}
