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
  testWidgets('renders a group invite notification with member names',
      (tester) async {
    await _pump(
      tester,
      messages: [
        _notification(
          kind: ChatNotificationKind.teamInvite,
          targetIds: const ['a2'],
        ),
      ],
      settings: _settings(),
    );

    expect(find.text('Alice invited Bob to join the group'), findsOneWidget);
  });

  testWidgets('a notification is horizontally centered', (tester) async {
    await _pump(
      tester,
      messages: [
        _notification(
          kind: ChatNotificationKind.teamInvite,
          targetIds: const ['a2'],
        ),
      ],
      settings: _settings(),
    );

    final text = tester.widget<Text>(
      find.text('Alice invited Bob to join the group'),
    );
    expect(text.textAlign, TextAlign.center);
  });

  testWidgets('a discussion group uses the discussion wording', (tester) async {
    await _pump(
      tester,
      messages: [
        _notification(
          kind: ChatNotificationKind.teamInvite,
          targetIds: const ['a2'],
        ),
      ],
      settings: _settings(kind: TeamKind.discussion),
    );

    expect(
      find.text('Alice invited Bob to join the discussion group'),
      findsOneWidget,
    );
  });

  testWidgets('a team info update renders its new name', (tester) async {
    await _pump(
      tester,
      messages: [
        _notification(
          kind: ChatNotificationKind.teamUpdateName,
          teamName: 'Skyward',
        ),
      ],
      settings: _settings(),
    );

    expect(
        find.text('Alice updated the group name to "Skyward"'), findsOneWidget);
  });

  testWidgets('a muted group disables the composer and shows the mute hint',
      (tester) async {
    await _pump(
      tester,
      messages: const [],
      settings: _settings(
        role: TeamRole.member,
        muteMode: TeamMuteMode.normalMembers,
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(field.decoration?.hintText, 'Mute');
  });

  testWidgets('the owner of a normal-muted group can still type',
      (tester) async {
    await _pump(
      tester,
      messages: const [],
      settings: _settings(
        role: TeamRole.owner,
        muteMode: TeamMuteMode.normalMembers,
      ),
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isTrue);
    expect(field.decoration?.hintText, 'Message');
  });

  testWidgets('turning the group mute on clears and disables the composer',
      (tester) async {
    final settings = StateProvider<TeamSettings>(
      (_) => _settings(role: TeamRole.member),
    );
    await _pump(
      tester,
      messages: const [],
      settings: _settings(role: TeamRole.member),
      teamsState: settings,
    );

    await tester.enterText(find.byType(TextField), 'Draft');
    await tester.pump();
    expect(find.text('Draft'), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ChatPage)),
    );
    container.read(settings.notifier).state = _settings(
      role: TeamRole.member,
      muteMode: TeamMuteMode.normalMembers,
    );
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(field.decoration?.hintText, 'Mute');
    expect(field.controller?.text, isEmpty);
  });
}

ChatMessage _notification({
  required ChatNotificationKind kind,
  List<String> targetIds = const [],
  String? teamName,
}) {
  return ChatMessage(
    id: 'n1',
    conversationId: 'team|1|t1',
    type: ChatMessageType.notification,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: 'a1',
    notification: ChatNotification(
      kind: kind,
      targetIds: targetIds,
      teamName: teamName,
    ),
    timestamp: DateTime(2026),
  );
}

TeamSettings _settings({
  TeamKind kind = TeamKind.advanced,
  TeamRole role = TeamRole.member,
  TeamMuteMode muteMode = TeamMuteMode.none,
}) {
  return TeamSettings(
    teamId: 't1',
    name: 'Team',
    kind: kind,
    myRole: role,
    memberCount: 3,
    inviteScope: TeamInviteScope.admins,
    updateInfoScope: TeamUpdateScope.admins,
    requireInviteeConsent: true,
    muteAllMembers: muteMode != TeamMuteMode.none,
    muteMode: muteMode,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required List<ChatMessage> messages,
  required TeamSettings settings,
  ProviderBase<TeamSettings>? teamsState,
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatMessageRepositoryProvider
            .overrideWithValue(_MessageRepository(messages)),
        friendRepositoryProvider.overrideWithValue(
          _Friends(const {'a1': 'Alice', 'a2': 'Bob'}),
        ),
        chatTeamMemberRepositoryProvider.overrideWithValue(_Members()),
        teamRepositoryProvider.overrideWithValue(_Teams()),
        teamSettingsProvider.overrideWith(
          (ref, teamId) async =>
              teamsState == null ? settings : ref.watch(teamsState),
        ),
        currentAccountIdProvider.overrideWith((ref) => 'me'),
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

class _Friends implements FriendRepository {
  _Friends(this.names);

  final Map<String, String> names;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    return FriendProfile(
      accountId: accountId,
      alias: null,
      name: names[accountId] ?? accountId,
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

class _Members implements ChatTeamMemberRepository {
  @override
  Future<List<ChatTeamMember>> loadMembers(String teamId) async => const [];

  @override
  Future<ChatTeamMember?> loadMember(String teamId, String accountId) async {
    return ChatTeamMember(accountId: accountId, name: accountId);
  }

  @override
  Future<ChatTeamRole> loadMyRole(String teamId, String accountId) async {
    return ChatTeamRole.member;
  }

  @override
  Future<bool> canMentionAll(String teamId, String? accountId) async => true;
}

class _Teams implements TeamRepository {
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
