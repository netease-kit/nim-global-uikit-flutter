// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import 'chat_theme.dart';

/// A [TextEditingController] that keeps @-mention tokens in sync with edits and
/// renders them in the composer's mention colour.
///
/// The composer owns the mention list because a plain [TextField] only stores
/// characters: every insertion or deletion has to move or drop the token
/// ranges that were recorded when a member was picked.
class MentionTextEditingController extends TextEditingController {
  MentionTextEditingController({super.text});

  List<ChatMessageMention> _mentions = const <ChatMessageMention>[];

  /// The mention tokens currently present in [text], ordered by position.
  List<ChatMessageMention> get mentions =>
      List<ChatMessageMention>.unmodifiable(_mentions);

  /// Whether any token is currently highlighted.
  bool get hasMentions => _mentions.isNotEmpty;

  /// Replaces the tracked mentions, for example after restoring a draft.
  void setMentions(List<ChatMessageMention> mentions) {
    _mentions = ChatMentionCodec.normalize(mentions, text);
    notifyListeners();
  }

  /// Replaces the range `[start, end)` with `@[name] ` and records the token.
  ///
  /// [name] must not include the leading `@`. The inserted token keeps a
  /// trailing space so the next word starts a normal text run.
  void insertMention({
    required int start,
    required int end,
    required String accountId,
    required String name,
    bool isAll = false,
  }) {
    final current = value;
    final from = start.clamp(0, current.text.length);
    final to = end.clamp(from, current.text.length);
    final token = '@$name ';
    final next = current.text.replaceRange(from, to, token);
    final delta = token.length - (to - from);
    final mentions = <ChatMessageMention>[];
    for (final mention in _mentions) {
      if (mention.end <= from) {
        mentions.add(mention);
      } else if (mention.start >= to) {
        mentions.add(mention.shifted(delta));
      }
      // A token overlapped by the replacement is dropped.
    }
    mentions.add(
      ChatMessageMention(
        accountId: accountId,
        text: '@$name',
        start: from,
        end: from + token.length - 1,
        isAll: isAll,
      ),
    );
    mentions.sort((a, b) => a.start.compareTo(b.start));
    _mentions = mentions;
    _apply(
      TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: from + token.length),
      ),
    );
  }

  /// Removes the character at [offset] when it is the lone `@` that opened the
  /// picker and the picker was dismissed without a selection.
  void removeDanglingAt(int offset) {
    final current = value;
    if (offset < 0 || offset >= current.text.length) {
      return;
    }
    if (current.text[offset] != '@') {
      return;
    }
    final next = current.text.replaceRange(offset, offset + 1, '');
    final mentions = _mentions
        .where((mention) => mention.end <= offset || mention.start > offset)
        .map(
          (mention) =>
              mention.start >= offset + 1 ? mention.shifted(-1) : mention,
        )
        .toList(growable: false);
    _mentions = mentions;
    _apply(
      TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: offset),
      ),
    );
  }

  @override
  set value(TextEditingValue newValue) {
    final old = super.value;
    if (old.text != newValue.text) {
      _mentions = _adjustMentions(old.text, newValue.text);
    }
    super.value = newValue;
  }

  void _apply(TextEditingValue next) {
    // Bypass the adjustment in the `value` setter: this change is programmatic
    // and already accounted for in [_mentions].
    final mentions = _mentions;
    super.value = next;
    _mentions = mentions;
  }

  List<ChatMessageMention> _adjustMentions(String before, String after) {
    if (before == after || _mentions.isEmpty) {
      return _mentions;
    }
    var prefix = 0;
    final maxPrefix =
        before.length < after.length ? before.length : after.length;
    while (prefix < maxPrefix && before[prefix] == after[prefix]) {
      prefix++;
    }
    var suffix = 0;
    final maxSuffix = (before.length - prefix) < (after.length - prefix)
        ? (before.length - prefix)
        : (after.length - prefix);
    while (suffix < maxSuffix &&
        before[before.length - 1 - suffix] ==
            after[after.length - 1 - suffix]) {
      suffix++;
    }
    // The edited range in [before]; an insertion has a zero-length range.
    final editStart = prefix;
    final editEnd = before.length - suffix;
    final delta = after.length - before.length;
    final adjusted = <ChatMessageMention>[];
    for (final mention in _mentions) {
      if (mention.end <= editStart) {
        adjusted.add(mention);
        continue;
      }
      if (mention.start >= editEnd) {
        adjusted.add(mention.shifted(delta));
        continue;
      }
      // Any edit touching a token invalidates it: the visible text no longer
      // matches the @ payload.
    }
    return ChatMentionCodec.normalize(adjusted, after);
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final text = value.text;
    if (_mentions.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    // Do not decorate while an IME composition is active: the platform owns
    // the composing range and re-colouring it breaks candidate handling.
    if (value.composing.isValid || text.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final mention in _mentions) {
      if (mention.start < cursor ||
          mention.end <= mention.start ||
          mention.end > text.length) {
        continue;
      }
      if (mention.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, mention.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(mention.start, mention.end),
          style: (style ?? const TextStyle()).copyWith(
            color: ChatTheme.mentionText,
          ),
        ),
      );
      cursor = mention.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }
    if (spans.isEmpty) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(style: style, children: spans);
  }
}
