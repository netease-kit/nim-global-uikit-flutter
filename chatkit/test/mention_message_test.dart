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
  testWidgets('renders incoming and outgoing mention chips', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _MentionRepository(),
          ),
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
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(402, 874),
              padding: EdgeInsets.only(top: 62, bottom: 34),
              viewPadding: EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: ChatPage(conversationId: 'p2p:a1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Figma `23808-11706`: incoming chip is light blue with dark-blue text.
    expect(find.text('@Aisha Patel'), findsNWidgets(2));
    final incomingText = tester.widget<Text>(find.text('@Aisha Patel').first);
    expect(incomingText.style?.color, ChatTheme.mentionText);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                ChatTheme.mentionChipIncoming,
      ),
      findsOneWidget,
    );

    // Figma `23808-11278`: outgoing chip is a darker blue with white text.
    final outgoingText = tester.widget<Text>(find.text('@Aisha Patel').last);
    expect(outgoingText.style?.color, Colors.white);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).color ==
                ChatTheme.mentionChipOutgoing,
      ),
      findsOneWidget,
    );
  });

  testWidgets('a plain text bubble keeps the link styling', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _MentionRepository(mentions: false),
          ),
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
          home: const MediaQuery(
            data: MediaQueryData(size: Size(402, 874)),
            child: ChatPage(conversationId: 'p2p:a1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('see https://example.com/a'), findsOneWidget);
  });
}

class _MentionRepository implements ChatMessageRepository {
  _MentionRepository({this.mentions = true});

  final bool mentions;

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
    return ChatMessagePage(
      messages: [
        _message(
          id: 'm1',
          conversationId: conversationId,
          direction: ChatMessageDirection.incoming,
          text: mentions ? '@Aisha Patel Ok,fine' : 'see https://example.com/a',
        ),
        _message(
          id: 'm2',
          conversationId: conversationId,
          direction: ChatMessageDirection.outgoing,
          text: '@Aisha Patel Alright, please hold on a moment.',
        ),
      ],
      hasMore: false,
    );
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
    return _message(
      id: 'm3',
      conversationId: request.conversationId,
      direction: ChatMessageDirection.outgoing,
      text: request.text ?? '',
    );
  }

  ChatMessage _message({
    required String id,
    required String conversationId,
    required ChatMessageDirection direction,
    required String text,
  }) {
    final start = text.indexOf('@');
    return ChatMessage(
      id: id,
      conversationId: conversationId,
      type: ChatMessageType.text,
      direction: direction,
      status: ChatMessageStatus.sent,
      senderId: direction == ChatMessageDirection.outgoing ? 'me' : 'a1',
      text: text,
      mentions: mentions && start >= 0
          ? [
              ChatMessageMention(
                accountId: 'a2',
                text: '@Aisha Patel',
                start: start,
                end: start + '@Aisha Patel'.length,
              ),
            ]
          : const [],
      timestamp: DateTime(2026, 1, 1, 0, 1),
    );
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async => null;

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

  @override
  Future<void> forwardMessage(
      String messageId, String targetConversationId) async {}

  @override
  Future<void> forwardMessages(
    List<String> messageIds,
    String targetConversationId, {
    bool merge = false,
  }) async {}
}
