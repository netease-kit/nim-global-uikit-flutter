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
  testWidgets('renders merged-forward messages as chat bubbles', (
    tester,
  ) async {
    final repository = _FakeMergedForwardRepository([
      _message(
        id: 'm1',
        senderId: 'u1',
        senderName: 'Lucas Reed',
        text: 'Hello from Lucas',
        timestamp: DateTime(2026, 1, 1, 10, 0),
      ),
      _message(
        id: 'm2',
        senderId: 'u2',
        senderName: 'Liam Carter',
        text: 'Hi from Liam',
        timestamp: DateTime(2026, 1, 1, 10, 1),
      ),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
          home: const ChatForwardDetailPage(
            messageIds: [],
            payload:
                '{"type":101,"data":{"sessionName":"Group Chat Conversation"}}',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The source conversation name is the centered header title.
    expect(find.text('Group Chat Conversation'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);

    // Every source message keeps its sender avatar, nickname and bubble.
    expect(find.text('LR'), findsOneWidget);
    expect(find.text('LC'), findsOneWidget);
    expect(find.text('Lucas Reed'), findsOneWidget);
    expect(find.text('Liam Carter'), findsOneWidget);

    final body = tester.widget<Text>(find.text('Hello from Lucas'));
    final bodyStyle = body.style ?? body.textSpan?.style;
    expect(bodyStyle?.fontSize, 15);
    expect(bodyStyle?.height, closeTo(24 / 15, .001));
  });
}

ChatMessage _message({
  required String id,
  required String senderId,
  required String senderName,
  required String text,
  required DateTime timestamp,
}) {
  return ChatMessage(
    id: id,
    conversationId: 'team:1',
    type: ChatMessageType.text,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: senderId,
    senderName: senderName,
    text: text,
    timestamp: timestamp,
  );
}

class _FakeMergedForwardRepository
    implements ChatMessageRepository, ChatMergedForwardRepository {
  _FakeMergedForwardRepository(this.messages);

  final List<ChatMessage> messages;

  @override
  Future<List<ChatMessage>> loadMergedMessages(String rawPayload) async {
    return messages;
  }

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
    return const ChatMessagePage(messages: [], hasMore: false);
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
  Future<ChatMessage> send(ChatSendRequest request) {
    throw UnimplementedError();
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
