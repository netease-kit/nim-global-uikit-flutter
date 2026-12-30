// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

/// The reaction emoji library shared by the repository and the chat UI.
///
/// [all] is the 112-emoji main grid in its canonical order (7 columns x 16
/// rows). A reaction's NIM quick-comment index is its 1-based position in
/// [all], matching the domestic UIKit's `MessageReactionConfig` mapping and
/// the emoji library preview.
class ChatReactionEmoji {
  ChatReactionEmoji._();

  /// Main grid order: gestures, confirmation/communication, faces, hearts,
  /// animals, then nature.
  static const List<String> all = <String>[
    // 手势/互动（20）
    '💯', '🎯', '👌', '🤝', '🙏', '✌️', '🤙', '🤞', '💪', '👋',
    '✋', '🖐️', '🙌', '🤲', '🫶', '🫰', '👉', '👈', '👍', '👏',
    // 确认 / 沟通 / 成绩（6）
    '✅', '❌', '👀', '💬', '🥇', '🏆',
    // 表情（38）
    '😍', '😘', '😎', '🤔', '😅', '😭', '😡', '🥰', '😇', '🤩',
    '😋', '😜', '🙄', '😱', '😴', '🤗', '😏', '😢', '😤', '🤯',
    '😳', '🥳', '😬', '🤓', '😈', '💀', '🤡', '👻', '🤖', '😺',
    '😸', '😹', '😻', '😼', '😽', '🙀', '😿', '😾',
    // 心 / 爱（18）
    '❤️', '🧡', '💛', '💚', '💙', '💜', '🖤', '🤍', '💔', '💖',
    '💗', '💓', '💞', '💕', '❣️', '💘', '💝', '💟',
    // 动物（22）
    '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼', '🐨', '🐯',
    '🦁', '🐮', '🐷', '🐸', '🐵', '🐔', '🐧', '🐦', '🦄', '🐝',
    '🐙', '🦀',
    // 自然 / 天气（8）
    '🌞', '⭐', '🌟', '✨', '⚡', '🔥', '🌈', '🌸',
  ];

  /// 1-based main-grid indexes of the shortcut row, in display order:
  /// 👌 🙏 💯 ✅ ❤️ 👍 👏. The shortcuts are reused from [all]; they are not
  /// removed from their original places in the main grid.
  static const List<int> quickIndexes = <int>[3, 5, 1, 21, 65, 19, 20];

  /// The shortcut row emojis, kept in sync with [quickIndexes].
  static const List<String> quick = <String>[
    '👌',
    '🙏',
    '💯',
    '✅',
    '❤️',
    '👍',
    '👏',
  ];

  /// Emoji keyed by its 1-based quick-comment index.
  static final Map<int, String> byIndex = Map<int, String>.unmodifiable(
    <int, String>{
      for (var i = 0; i < all.length; i++) i + 1: all[i],
    },
  );

  /// 1-based main-grid index of [emoji], or null when it is not in [all].
  static int? indexOf(String emoji) => _indexByEmoji[emoji];

  /// Emoji at the 1-based quick-comment [index], or null when out of range.
  static String? emojiAt(int index) => byIndex[index];

  static final Map<String, int> _indexByEmoji = Map<String, int>.unmodifiable(
    <String, int>{
      for (final entry in byIndex.entries) entry.value: entry.key,
    },
  );
}
