// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/src/chat_theme.dart';
import 'package:chatkit/src/mention_input_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('inserts a mention token and paints it blue', (tester) async {
    final controller = MentionTextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            controller.insertMention(
              start: 0,
              end: 1,
              accountId: 'a1',
              name: 'Alice',
            );
            expect(controller.text, '@Alice ');
            expect(controller.selection.baseOffset, 7);
            expect(controller.mentions, hasLength(1));
            final span = controller.buildTextSpan(
              context: context,
              style: const TextStyle(fontSize: 14),
              withComposing: false,
            );
            final children = span.children!.cast<TextSpan>();
            expect(children.first.text, '@Alice');
            expect(children.first.style?.color, ChatTheme.mentionText);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });

  testWidgets('typing after a mention keeps it', (tester) async {
    final controller = MentionTextEditingController();
    controller.insertMention(
      start: 0,
      end: 1,
      accountId: 'a1',
      name: 'Alice',
    );
    controller.value = const TextEditingValue(
      text: '@Alice hello',
      selection: TextSelection.collapsed(offset: 12),
    );

    expect(controller.mentions, hasLength(1));
    expect(controller.mentions.single.start, 0);
    expect(controller.mentions.single.end, 6);
  });

  testWidgets('typing mid-mention drops the token', (tester) async {
    final controller = MentionTextEditingController();
    controller.insertMention(
      start: 0,
      end: 1,
      accountId: 'a1',
      name: 'Alice',
    );
    controller.value = const TextEditingValue(
      text: '@Alixce ',
      selection: TextSelection.collapsed(offset: 5),
    );

    expect(controller.mentions, isEmpty);
  });

  testWidgets('deleting one character of a mention drops the token',
      (tester) async {
    final controller = MentionTextEditingController();
    controller.insertMention(
      start: 0,
      end: 1,
      accountId: 'a1',
      name: 'Alice',
    );
    controller.value = const TextEditingValue(
      text: '@Alic ',
      selection: TextSelection.collapsed(offset: 6),
    );

    expect(controller.mentions, isEmpty);
  });

  testWidgets('shifts a mention when text is inserted before it',
      (tester) async {
    final controller = MentionTextEditingController();
    controller.insertMention(
      start: 0,
      end: 1,
      accountId: 'a1',
      name: 'Alice',
    );
    controller.value = const TextEditingValue(
      text: 'hi @Alice ',
      selection: TextSelection.collapsed(offset: 3),
    );

    expect(controller.mentions, hasLength(1));
    expect(controller.mentions.single.start, 3);
    expect(controller.mentions.single.end, 9);
  });

  testWidgets('restored draft mentions survive', (tester) async {
    final controller = MentionTextEditingController(text: 'hi @Alice ');
    controller.setMentions(
      const [
        ChatMessageMention(
          accountId: 'a1',
          text: '@Alice',
          start: 3,
          end: 9,
        ),
      ],
    );

    expect(controller.mentions, hasLength(1));
    expect(controller.mentions.single.accountId, 'a1');
  });

  testWidgets('removes the dangling @ when the picker is dismissed',
      (tester) async {
    final controller = MentionTextEditingController();
    controller.value = const TextEditingValue(
      text: 'hello @',
      selection: TextSelection.collapsed(offset: 7),
    );

    controller.removeDanglingAt(6);

    expect(controller.text, 'hello ');
    expect(controller.selection.baseOffset, 6);
  });
}
