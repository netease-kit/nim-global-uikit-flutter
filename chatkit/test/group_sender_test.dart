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
  testWidgets('group sender name prefers the friend remark', (tester) async {
    await _pump(
      tester,
      friend: _Friend(alias: 'Remark', name: 'Alice'),
      member: _Member('GroupNick'),
    );

    expect(find.text('Remark'), findsOneWidget);
    expect(find.text('GroupNick'), findsNothing);
  });

  testWidgets('group sender name falls back to the group nickname',
      (tester) async {
    await _pump(
      tester,
      friend: _Friend(alias: null, name: 'Alice'),
      member: _Member('GroupNick'),
    );

    expect(find.text('GroupNick'), findsOneWidget);
  });

  testWidgets(
      'group sender name falls back to the account name and uses the '
      'domestic avatar initials', (tester) async {
    await _pump(
      tester,
      friend: _Friend(alias: null, name: 'Alice'),
      member: _Member('a1'),
    );

    expect(find.text('Alice'), findsOneWidget);
    // Domestic avatar fallback uses the last two characters of the name.
    expect(find.text('ce'), findsOneWidget);
  });
  testWidgets('consecutive messages from one sender share one avatar and name',
      (tester) async {
    await _pump(
      tester,
      friend: _Friend(
        alias: null,
        name: 'Alice',
        names: const {'a2': 'Bob'},
      ),
      member: _Member(''),
      messages: [
        _message('m4', 'a2', 'New sender', DateTime(2026, 1, 1, 0, 4)),
        _message('m3', 'a1', 'Third', DateTime(2026, 1, 1, 0, 3)),
        _message('m2', 'a1', 'Second', DateTime(2026, 1, 1, 0, 2)),
        _message('m1', 'a1', 'First', DateTime(2026, 1, 1, 0, 1)),
      ],
    );

    // One avatar and one nickname for the three consecutive Alice messages.
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('ce'), findsOneWidget);
    // The next sender starts a new run.
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('ob'), findsOneWidget);
  });

  testWidgets('a group tip does not hide the first normal message avatar',
      (tester) async {
    await _pump(
      tester,
      friend: _Friend(alias: null, name: 'Alice'),
      member: _Member(''),
      messages: [
        _message('m1', 'a1', 'Hello', DateTime(2026, 1, 1, 0, 2)),
        _systemMessage(
          'tip1',
          ChatMessageType.tip,
          'Group created',
          DateTime(2026, 1, 1, 0, 1),
        ),
      ],
    );

    expect(find.text('Group created'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('ce'), findsOneWidget);
  });

  testWidgets('a notification starts a new sender run', (tester) async {
    await _pump(
      tester,
      friend: _Friend(alias: null, name: 'Alice'),
      member: _Member(''),
      messages: [
        _message('m2', 'a1', 'Second', DateTime(2026, 1, 1, 0, 3)),
        _systemMessage(
          'notice1',
          ChatMessageType.notification,
          'A member joined',
          DateTime(2026, 1, 1, 0, 2),
        ),
        _message('m1', 'a1', 'First', DateTime(2026, 1, 1, 0, 1)),
      ],
    );

    expect(find.text('A member joined'), findsOneWidget);
    expect(find.text('Alice'), findsNWidgets(2));
    expect(find.text('ce'), findsNWidgets(2));
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required _Friend friend,
  required _Member member,
  List<ChatMessage>? messages,
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatMessageRepositoryProvider
            .overrideWithValue(_MessageRepository(messages)),
        friendRepositoryProvider.overrideWithValue(friend),
        chatTeamMemberRepositoryProvider.overrideWithValue(member),
        teamRepositoryProvider.overrideWithValue(_TeamRepository()),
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
        home: const ChatPage(
          conversationId: 'team|1|t1',
          conversationType: 'team',
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Friend implements FriendRepository {
  _Friend({
    required this.alias,
    required this.name,
    this.names = const {},
  });

  final String? alias;
  final String name;
  final Map<String, String> names;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    return FriendProfile(
      accountId: accountId,
      alias: alias,
      name: names[accountId] ?? name,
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

class _Member implements ChatTeamMemberRepository {
  _Member(this.name);

  final String name;

  @override
  Future<List<ChatTeamMember>> loadMembers(String teamId) async {
    return [ChatTeamMember(accountId: 'a1', name: name)];
  }

  @override
  Future<ChatTeamMember?> loadMember(String teamId, String accountId) async {
    return ChatTeamMember(accountId: accountId, name: name);
  }

  @override
  Future<ChatTeamRole> loadMyRole(String teamId, String accountId) async {
    return ChatTeamRole.member;
  }

  @override
  Future<bool> canMentionAll(String teamId, String? accountId) async => true;
}

class _TeamRepository implements TeamRepository {
  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<TeamProfile> loadTeamProfile(String teamId) async {
    return TeamProfile(
      teamId: teamId,
      name: 'Team',
      avatarUrl: null,
      intro: '',
      ownerAccountId: 'a1',
      memberCount: 3,
      isValid: true,
      isJoined: true,
    );
  }

  @override
  Future<List<TeamSummary>> loadJoinedTeams() async => const [];

  @override
  Future<TeamProfile?> searchTeam(String teamId) async => null;

  @override
  Future<TeamJoinOutcome> applyJoinTeam(String teamId) async =>
      TeamJoinOutcome.requested;
}

class _MessageRepository implements ChatMessageRepository {
  _MessageRepository(this.messages);

  final List<ChatMessage>? messages;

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
      messages: messages ??
          [
            ChatMessage(
              id: 'm1',
              conversationId: 'team|1|t1',
              type: ChatMessageType.text,
              direction: ChatMessageDirection.incoming,
              status: ChatMessageStatus.sent,
              senderId: 'a1',
              text: 'Hello',
              timestamp: DateTime(2026),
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

ChatMessage _systemMessage(
  String id,
  ChatMessageType type,
  String text,
  DateTime time, {
  String senderId = 'a1',
}) {
  return ChatMessage(
    id: id,
    conversationId: 'team|1|t1',
    type: type,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: senderId,
    text: text,
    timestamp: time,
  );
}

ChatMessage _message(String id, String senderId, String text, DateTime time) {
  return ChatMessage(
    id: id,
    conversationId: 'team|1|t1',
    type: ChatMessageType.text,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: senderId,
    text: text,
    timestamp: time,
  );
}
