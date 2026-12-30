import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('direct chat header prefers remark, avatar uses the name',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'p2p|1|a1',
      repository: _FriendRepository(
        alias: '小卢',
        name: 'Lucas Reed',
        avatarUrl: null,
      ),
    );

    // Title: remark wins.
    expect(find.text('小卢'), findsOneWidget);
    // Avatar: a missing picture falls back to initials of the *name*.
    expect(find.text('LR'), findsOneWidget);
  });

  testWidgets('blank remark falls through to the name', (tester) async {
    await _pump(
      tester,
      conversationId: 'p2p|1|a1',
      repository: _FriendRepository(
        alias: '   ',
        name: 'Lucas Reed',
        avatarUrl: null,
      ),
    );

    expect(find.text('Lucas Reed'), findsOneWidget);
    expect(find.text('LR'), findsOneWidget);
  });

  testWidgets('missing name falls back to the account id', (tester) async {
    await _pump(
      tester,
      conversationId: 'p2p|1|a1',
      repository: _FriendRepository(
        alias: null,
        name: null,
        avatarUrl: null,
      ),
    );

    expect(find.text('a1'), findsOneWidget);
  });

  testWidgets('group header falls back to the team id', (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t9',
      conversationType: 'team',
      teamRepository: _TeamRepository(name: '   ', avatarUrl: null),
    );
    expect(find.text('t9'), findsOneWidget);
  });

  testWidgets('group header shows the team name and its initials',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t9',
      conversationType: 'team',
      teamRepository: _TeamRepository(name: '产品组', avatarUrl: null),
    );
    expect(find.text('产品组'), findsOneWidget);
    expect(find.text('产品'), findsOneWidget);
  });

  testWidgets('tapping a direct chat header opens the peer profile',
      (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) =>
              const ChatPage(conversationId: 'p2p|1|a1'),
        ),
        GoRoute(
          name: UIKitRouteNames.contactProfile,
          path: UIKitRoutePaths.contactProfile,
          builder: (context, state) => Scaffold(
            body: Text(
              'profile ${state.uri.queryParameters[UIKitRouteParams.accountId]}',
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(_MessageRepository()),
          friendRepositoryProvider.overrideWithValue(
            _FriendRepository(
              alias: null,
              name: 'Lucas Reed',
              avatarUrl: null,
            ),
          ),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Direct chats have no settings entry, only the profile and call actions.
    expect(find.byKey(const ValueKey('chat-header-more')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('chat-header-profile')));
    await tester.pumpAndSettle();
    expect(find.text('profile a1'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  required String conversationId,
  String? conversationType,
  _FriendRepository? repository,
  _TeamRepository? teamRepository,
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatMessageRepositoryProvider.overrideWithValue(_MessageRepository()),
        if (repository != null)
          friendRepositoryProvider.overrideWithValue(repository),
        if (teamRepository != null)
          teamRepositoryProvider.overrideWithValue(teamRepository),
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
          conversationId: conversationId,
          conversationType: conversationType,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FriendRepository implements FriendRepository {
  _FriendRepository({
    required this.alias,
    required this.name,
    required this.avatarUrl,
  });

  final String? alias;
  final String? name;
  final String? avatarUrl;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    return FriendProfile(
      accountId: accountId,
      alias: alias,
      name: name,
      avatarUrl: avatarUrl,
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

class _TeamRepository implements TeamRepository {
  _TeamRepository({required this.name, required this.avatarUrl});

  final String name;
  final String? avatarUrl;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<TeamProfile> loadTeamProfile(String teamId) async {
    return TeamProfile(
      teamId: teamId,
      name: name,
      avatarUrl: avatarUrl,
      intro: '',
      ownerAccountId: 'a1',
      memberCount: 2,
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
