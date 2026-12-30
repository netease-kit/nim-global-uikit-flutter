// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/src/message_actions.dart';
import 'package:chatkit/src/reaction_emoji.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reaction palette matches the emoji library and its order', () {
    expect(kQuickReactions, ChatReactionEmoji.quick);
    expect(kReactionPalette, ChatReactionEmoji.all);
    expect(kQuickReactions, <String>['👌', '🙏', '💯', '✅', '❤️', '👍', '👏']);
    expect(kReactionPalette, hasLength(112));
    expect(kReactionPalette.first, '💯');
    expect(kReactionPalette.last, '🌸');
  });

  testWidgets('known reaction emojis render the bundled asset', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReactionEmoji(emoji: '👌', size: 26),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image));
    final provider = image.image as AssetImage;
    expect(provider.assetName, 'assets/reaction_emoji/003.png');
    expect(provider.package, 'chatkit');
  });

  testWidgets('unknown reaction emojis fall back to the system glyph',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReactionEmoji(emoji: '🦖', size: 26),
      ),
    );

    expect(find.byType(Image), findsNothing);
    expect(find.text('🦖'), findsOneWidget);
  });

  testWidgets('reaction panel shows the shortcuts in order and reports a tap',
      (tester) async {
    String? reacted;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showReactionPanel(
                  context,
                  outgoing: false,
                  messagePreview: const SizedBox(width: 120, height: 40),
                  onReact: (emoji) => reacted = emoji,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final quick = <String>[];
    for (final emoji in ChatReactionEmoji.quick) {
      final finder = find.byKey(ValueKey('reaction-quick-$emoji'));
      expect(finder, findsOneWidget, reason: emoji);
      quick.add(
        tester
            .widget<ReactionEmoji>(
              find.descendant(of: finder, matching: find.byType(ReactionEmoji)),
            )
            .emoji,
      );
    }
    expect(quick, kQuickReactions);

    // The main grid starts with the first emoji of the library.
    expect(
      find.byKey(const ValueKey('reaction-palette-💯')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('reaction-quick-❤️')));
    await tester.pumpAndSettle();
    expect(reacted, '❤️');
  });
}
