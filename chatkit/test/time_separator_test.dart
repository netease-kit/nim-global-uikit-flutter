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
  testWidgets('messages within five minutes share one timestamp',
      (tester) async {
    final base = _todayAt(10, 0);
    await _pump(tester, [
      _message('m2', base.add(const Duration(minutes: 4))),
      _message('m1', base),
    ]);

    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('10:04'), findsNothing);
  });

  testWidgets('a gap longer than five minutes adds a timestamp',
      (tester) async {
    final base = _todayAt(10, 0);
    await _pump(tester, [
      _message('m2', base.add(const Duration(minutes: 6))),
      _message('m1', base),
    ]);

    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('10:06'), findsOneWidget);
  });
}

DateTime _todayAt(int hour, int minute) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, hour, minute);
}

ChatMessage _message(String id, DateTime time) {
  return ChatMessage(
    id: id,
    conversationId: 'p2p|1|a1',
    type: ChatMessageType.text,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: 'a1',
    text: id,
    timestamp: time,
  );
}

Future<void> _pump(WidgetTester tester, List<ChatMessage> messages) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatMessageRepositoryProvider.overrideWithValue(
          _MessageRepository(messages),
        ),
        friendRepositoryProvider.overrideWithValue(_FriendRepository()),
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
        home: const ChatPage(conversationId: 'p2p|1|a1'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _MessageRepository implements ChatMessageRepository {
  _MessageRepository(this.messages);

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

class _FriendRepository implements FriendRepository {
  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    return FriendProfile(
      accountId: accountId,
      alias: null,
      name: 'Alice',
      avatarUrl: null,
      birthday: null,
      mobile: null,
      email: null,
      signature: null,
      isFriend: true,
      isBlocked: false,
    );
  }

  @override
  Future<List<FriendSummary>> loadFriends() async => const [];

  @override
  Future<void> updateAlias(String accountId, String alias) async {}

  @override
  Future<void> setBlocked(String accountId, bool blocked) async {}

  @override
  Future<void> deleteFriend(String accountId) async {}

  @override
  Future<void> addFriend(String accountId, {String? postscript}) async {}
}
