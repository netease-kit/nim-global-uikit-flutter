// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the domestic file card with name and size',
      (tester) async {
    await _pump(tester, [
      _message(
        id: 'm1',
        type: ChatMessageType.file,
        attachment: const ChatAttachment(
          fileName: 'proposal.pdf',
          size: 1536,
        ),
      ),
    ]);

    expect(find.text('proposal.pdf'), findsOneWidget);
    expect(find.text('1.54 KB'), findsOneWidget);
    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the merged forward card with its message count',
      (tester) async {
    await _pump(tester, [
      _message(
        id: 'm1',
        type: ChatMessageType.mergedForward,
        attachment: const ChatAttachment(
          raw: '{"type":"merge","messageIds":["a","b"]}',
        ),
      ),
    ]);

    expect(find.text('Forwarded messages'), findsOneWidget);
    expect(find.text('2 messages'), findsOneWidget);
    expect(find.text('Chat history'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders video with a play button and duration', (tester) async {
    await _pump(tester, [
      _message(
        id: 'm1',
        type: ChatMessageType.video,
        attachment: const ChatAttachment(
          width: 640,
          height: 360,
          duration: 65000,
        ),
      ),
    ]);

    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.text('1:05'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders a call record with its type', (tester) async {
    await _pump(tester, [
      _message(
        id: 'm1',
        type: ChatMessageType.call,
        attachment: const ChatAttachment(callType: 2),
      ),
    ]);

    expect(find.byIcon(Icons.videocam_outlined), findsOneWidget);
    expect(find.text('Video call'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders an image placeholder for a missing attachment',
      (tester) async {
    await _pump(tester, [
      _message(
        id: 'm1',
        type: ChatMessageType.image,
        attachment: const ChatAttachment(width: 400, height: 300),
      ),
    ]);

    expect(find.byType(Image), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('group chat keeps a long outgoing text and receipt in bounds',
      (tester) async {
    await _pump(
      tester,
      [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Hello, I am the front-end developer for this project, and I '
              'would like a design draft detailing the mobile version.',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 1,
            totalCount: 3,
          ),
        ),
      ],
      team: true,
    );

    expect(tester.takeException(), isNull);
  });
}

ChatMessage _message({
  required String id,
  String conversationId = 'p2p|1|a1',
  ChatMessageType type = ChatMessageType.text,
  String? text,
  ChatAttachment? attachment,
  ChatReadReceipt? receipt,
}) {
  return ChatMessage(
    id: id,
    conversationId: conversationId,
    type: type,
    direction: ChatMessageDirection.outgoing,
    status: ChatMessageStatus.sent,
    senderId: 'me',
    text: text,
    attachment: attachment,
    receipt: receipt,
    timestamp: DateTime(2026, 1, 1, 0, 1),
  );
}

Future<void> _pump(
  WidgetTester tester,
  List<ChatMessage> messages, {
  bool team = false,
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatMessageRepositoryProvider.overrideWithValue(
          _FakeMessageRepository(messages),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          ChatKitLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: ChatKitLocalizations.supportedLocales,
        home: ChatPage(
          conversationId: team ? 'team|1|t1' : 'p2p|1|a1',
          conversationType: team ? 'team' : 'p2p',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeMessageRepository implements ChatMessageRepository {
  _FakeMessageRepository(this.messages);

  final List<ChatMessage> messages;

  @override
  Stream<ChatMessageEvent> get events => const Stream.empty();

  @override
  Stream<ChatMessageProgress> get progress => const Stream.empty();

  @override
  Future<ChatMessagePage> loadHistory({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return ChatMessagePage(messages: messages, hasMore: false);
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
  Future<ChatMessage> send(ChatSendRequest request) async {
    return ChatMessage(
      id: 'sent',
      conversationId: request.conversationId,
      type: request.type,
      direction: ChatMessageDirection.outgoing,
      status: ChatMessageStatus.sent,
      senderId: 'me',
      text: request.text,
      timestamp: DateTime(2026),
    );
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async => null;

  @override
  Future<void> forwardMessage(
    String messageId,
    String targetConversationId,
  ) async {}

  @override
  Future<void> forwardMessages(
    List<String> messageIds,
    String targetConversationId, {
    bool merge = false,
  }) async {}

  @override
  Future<void> resend(String messageId) async {}

  @override
  Future<void> delete(String messageId, {bool onlyLocal = false}) async {}

  @override
  Future<void> recall(String messageId) async {}

  @override
  Future<void> addReaction(String messageId, String emoji) async {}

  @override
  Future<void> removeReaction(String messageId, String emoji) async {}
}
