// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:chatkit/src/reactions_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late _FakeMessageRepository repository;
  late ChatController controller;

  ChatMessage message({
    String id = 'm1',
    List<ChatReaction> reactions = const <ChatReaction>[],
  }) {
    return ChatMessage(
      id: id,
      conversationId: 'c1',
      type: ChatMessageType.text,
      direction: ChatMessageDirection.incoming,
      status: ChatMessageStatus.sent,
      senderId: 'other',
      text: 'Hello',
      timestamp: DateTime(2026),
      reactions: reactions,
    );
  }

  setUp(() {
    repository = _FakeMessageRepository(message());
    controller = ChatController(
      repository: repository,
      conversationId: 'c1',
      currentAccountId: 'me',
    );
  });

  tearDown(() {
    controller.dispose();
    repository.dispose();
  });

  test('reactions pushed by other accounts update the loaded message',
      () async {
    await pumpEventQueue();

    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'm1',
        emoji: '👍',
        operatorId: 'other',
        added: true,
      ),
    );
    await pumpEventQueue();

    var reactions = controller.state.messages.single.reactions;
    expect(reactions, hasLength(1));
    expect(reactions.single.emoji, '👍');
    expect(reactions.single.count, 1);
    expect(reactions.single.reactedByMe, isFalse);

    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'm1',
        emoji: '👍',
        operatorId: 'third',
        added: true,
      ),
    );
    await pumpEventQueue();
    reactions = controller.state.messages.single.reactions;
    expect(reactions.single.count, 2);

    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'm1',
        emoji: '👍',
        operatorId: 'other',
        added: false,
      ),
    );
    await pumpEventQueue();
    reactions = controller.state.messages.single.reactions;
    expect(reactions.single.count, 1);
  });

  test('own add notification does not double count the optimistic update',
      () async {
    await pumpEventQueue();

    await controller.addReaction('m1', '❤️');
    expect(controller.state.messages.single.reactions.single.count, 1);
    expect(
        controller.state.messages.single.reactions.single.reactedByMe, isTrue);

    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'm1',
        emoji: '❤️',
        operatorId: 'me',
        added: true,
      ),
    );
    await pumpEventQueue();
    final reaction = controller.state.messages.single.reactions.single;
    expect(reaction.count, 1);
    expect(reaction.reactedByMe, isTrue);

    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'm1',
        emoji: '❤️',
        operatorId: 'me',
        added: false,
      ),
    );
    await pumpEventQueue();
    expect(controller.state.messages.single.reactions, isEmpty);
  });

  test('notification arriving before the add call completes is not lost',
      () async {
    await pumpEventQueue();
    final gate = Completer<void>();
    repository.addGate = gate;

    final pending = controller.addReaction('m1', '🔥');
    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'm1',
        emoji: '🔥',
        operatorId: 'me',
        added: true,
      ),
    );
    await pumpEventQueue();
    expect(controller.state.messages.single.reactions.single.count, 1);

    gate.complete();
    await pending;
    final reaction = controller.state.messages.single.reactions.single;
    expect(reaction.count, 1);
    expect(reaction.reactedByMe, isTrue);
  });

  test('notifications can match a message by its server id', () async {
    await pumpEventQueue();
    final serverIdRepository = _FakeMessageRepository(message(id: 's1'));
    final serverIdController = ChatController(
      repository: serverIdRepository,
      conversationId: 'c1',
      currentAccountId: 'me',
    );
    addTearDown(() {
      serverIdController.dispose();
      serverIdRepository.dispose();
    });
    await pumpEventQueue();

    serverIdRepository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: null,
        serverMessageId: 's1',
        emoji: '👍',
        operatorId: 'other',
        added: true,
      ),
    );
    await pumpEventQueue();

    final reaction = serverIdController.state.messages.single.reactions.single;
    expect(reaction.emoji, '👍');
    expect(reaction.count, 1);
  });

  test('updates for unknown messages or conversations are ignored', () async {
    await pumpEventQueue();

    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c1',
        messageId: 'unknown',
        emoji: '👍',
        operatorId: 'other',
        added: true,
      ),
    );
    repository.eventController.add(
      const ChatMessageReactionChanged(
        'c2',
        messageId: 'm1',
        emoji: '👍',
        operatorId: 'other',
        added: true,
      ),
    );
    await pumpEventQueue();

    expect(controller.state.messages, hasLength(1));
    expect(controller.state.messages.single.reactions, isEmpty);
  });

  testWidgets('the quick add chip has a 1px white border', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ReactionsBar(
            reactions: const <ChatReaction>[],
            outgoing: false,
            onAdd: () {},
            onToggle: (_) {},
          ),
        ),
      ),
    );

    final container = tester.widget<Container>(
      find
          .ancestor(
            of: find.byIcon(Icons.add_reaction_outlined),
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = container.decoration! as BoxDecoration;
    final border = decoration.border! as Border;
    expect(border.top.width, 1);
    expect(border.top.color, Colors.white);
    expect(border.left.color, Colors.white);
    expect(border.right.color, Colors.white);
    expect(border.bottom.color, Colors.white);
  });
}

class _FakeMessageRepository implements ChatMessageRepository {
  _FakeMessageRepository(this.message);

  final ChatMessage message;
  final eventController = StreamController<ChatMessageEvent>.broadcast();
  Completer<void>? addGate;

  @override
  Stream<ChatMessageEvent> get events => eventController.stream;

  @override
  Stream<ChatMessageProgress> get progress => const Stream.empty();

  @override
  Future<ChatMessagePage> loadHistory({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return ChatMessagePage(messages: [message], hasMore: false);
  }

  @override
  Future<ChatMessagePage> loadMore({
    required String conversationId,
    required ChatMessageAnchor anchor,
    int limit = 30,
  }) async {
    return const ChatMessagePage(messages: [], hasMore: false);
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async => null;

  @override
  Future<ChatMessage> send(ChatSendRequest request) async {
    return ChatMessage(
      id: 'm2',
      conversationId: request.conversationId,
      type: request.type,
      direction: ChatMessageDirection.outgoing,
      status: ChatMessageStatus.sent,
      senderId: 'me',
      text: request.text,
      timestamp: DateTime(2026, 1, 1),
    );
  }

  @override
  Future<void> resend(String messageId) async {}

  @override
  Future<void> delete(String messageId, {bool onlyLocal = false}) async {}

  @override
  Future<void> recall(String messageId) async {}

  @override
  Future<void> addReaction(String messageId, String emoji) async {
    final gate = addGate;
    if (gate != null) {
      await gate.future;
    }
  }

  @override
  Future<void> removeReaction(String messageId, String emoji) async {}

  @override
  Future<void> forwardMessage(
      String messageId, String targetConversationId) async {}

  @override
  Future<void> forwardMessages(
    List<String> messageIds,
    String targetConversationId, {
    bool merge = false,
  }) async {}

  void dispose() {
    unawaited(eventController.close());
  }
}
