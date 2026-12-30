// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps the 112-emoji reaction library in canonical order', () {
    expect(ChatReactionEmoji.all, hasLength(112));
    expect(ChatReactionEmoji.all.toSet(), hasLength(112));
    expect(ChatReactionEmoji.all.first, '💯');
    expect(ChatReactionEmoji.all.last, '🌸');
    // Group boundaries: gestures, confirmation, faces, hearts, animals, nature.
    expect(ChatReactionEmoji.all[19], '👏');
    expect(ChatReactionEmoji.all[20], '✅');
    expect(ChatReactionEmoji.all[26], '😍');
    expect(ChatReactionEmoji.all[64], '❤️');
    expect(ChatReactionEmoji.all[82], '🐶');
    expect(ChatReactionEmoji.all[104], '🌞');
  });

  test('maps emojis to the 1-based NIM quick-comment index', () {
    expect(ChatReactionEmoji.indexOf('💯'), 1);
    expect(ChatReactionEmoji.indexOf('👌'), 3);
    expect(ChatReactionEmoji.indexOf('🙏'), 5);
    expect(ChatReactionEmoji.indexOf('👍'), 19);
    expect(ChatReactionEmoji.indexOf('👏'), 20);
    expect(ChatReactionEmoji.indexOf('✅'), 21);
    expect(ChatReactionEmoji.indexOf('❤️'), 65);
    expect(ChatReactionEmoji.indexOf('🌸'), 112);
    expect(ChatReactionEmoji.indexOf('not-an-emoji'), isNull);

    expect(ChatReactionEmoji.emojiAt(1), '💯');
    expect(ChatReactionEmoji.emojiAt(112), '🌸');
    expect(ChatReactionEmoji.emojiAt(0), isNull);
    expect(ChatReactionEmoji.emojiAt(113), isNull);
    expect(ChatReactionEmoji.byIndex, hasLength(112));
  });

  test('quick row reuses the main-grid indexes in display order', () {
    expect(
      ChatReactionEmoji.quickIndexes,
      <int>[3, 5, 1, 21, 65, 19, 20],
    );
    expect(
      ChatReactionEmoji.quick,
      <String>['👌', '🙏', '💯', '✅', '❤️', '👍', '👏'],
    );
    expect(
      <String>[
        for (final index in ChatReactionEmoji.quickIndexes)
          ChatReactionEmoji.all[index - 1],
      ],
      ChatReactionEmoji.quick,
    );
  });
}
