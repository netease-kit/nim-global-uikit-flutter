// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

void main() {
  testWidgets('message tab shows the initial prompt and all tabs', (
    tester,
  ) async {
    await tester.pumpWidget(
      _scope(const ChatSearchPage(conversationId: 'p2p:a1')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Photos/Videos'), findsOneWidget);
    expect(find.text('Search Messages'), findsOneWidget);
  });

  testWidgets('documents tab lists all file messages', (tester) async {
    final now = DateTime.now();
    final date = DateTime(now.year, 9, 21);
    final documents = [
      _message(
        id: 'file-1',
        type: ChatMessageType.file,
        fileName: 'Test Document.pdf',
        timestamp: date,
      ),
      _message(
        id: 'file-2',
        type: ChatMessageType.file,
        fileName: 'PowerPoint.ppt',
        timestamp: date,
      ),
    ];
    await tester.pumpWidget(
      _scope(
        const ChatSearchPage(
          conversationId: 'p2p:a1',
          initialTab: ChatSearchTabs.documents,
        ),
        content: _FakeChatContentRepository(documents: documents),
        profile: _profile('Emma Wilson'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Test Document.pdf'), findsOneWidget);
    expect(find.text('PowerPoint.ppt'), findsOneWidget);
    expect(find.text('Emma Wilson'), findsNWidgets(2));
    expect(
      find.text(' · ${DateFormat.MMMd('en').format(date)}'),
      findsNWidgets(2),
    );
    expect(find.text('No documents yet'), findsNothing);
  });

  testWidgets('documents tab searches only file messages', (tester) async {
    final search = _FakeMessageSearchRepository(
      results: [
        _message(
          id: 'file-3',
          type: ChatMessageType.file,
          fileName: 'Quarterly Report.pdf',
        ),
      ],
    );
    await tester.pumpWidget(
      _scope(
        const ChatSearchPage(
          conversationId: 'p2p:a1',
          initialTab: ChatSearchTabs.documents,
        ),
        content: _FakeChatContentRepository(),
        search: search,
        profile: _profile('Emma Wilson'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No documents yet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Report');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(search.requests.single.keyword, 'Report');
    expect(search.requests.single.types, {ChatMessageType.file});
    expect(find.text('Quarterly Report.pdf'), findsOneWidget);
  });

  testWidgets('message search shows sender and highlighted snippet', (
    tester,
  ) async {
    final search = _FakeMessageSearchRepository(
      results: [
        _message(
          id: 'm2',
          type: ChatMessageType.text,
          text: 'Please we revisit the design guidelines for better clarity.',
        ),
      ],
    );
    await tester.pumpWidget(
      _scope(
        const ChatSearchPage(conversationId: 'p2p:a1'),
        content: _FakeChatContentRepository(),
        search: search,
        profile: _profile('Samantha Young'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Search Messages'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'we');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(search.requests.single.keyword, 'we');
    expect(search.requests.single.types, isEmpty);
    expect(find.text('Samantha Young'), findsOneWidget);
    expect(find.textContaining('revisit the design'), findsOneWidget);
  });

  testWidgets('photos/videos tab groups media by month', (tester) async {
    final now = DateTime.now();
    final september = DateTime(now.year, 9, 21);
    final august = DateTime(now.year, 8, 15);
    final media = [
      _message(
        id: 'image-1',
        type: ChatMessageType.image,
        timestamp: september,
      ),
      _message(
        id: 'video-1',
        type: ChatMessageType.video,
        timestamp: august,
      ),
    ];
    await tester.pumpWidget(
      _scope(
        const ChatSearchPage(
          conversationId: 'p2p:a1',
          initialTab: ChatSearchTabs.media,
        ),
        content: _FakeChatContentRepository(media: media),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(DateFormat.MMMM('en').format(september)),
      findsOneWidget,
    );
    expect(find.text(DateFormat.MMMM('en').format(august)), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_fill), findsOneWidget);
  });

  testWidgets('photos/videos search filters only image and video messages', (
    tester,
  ) async {
    final search = _FakeMessageSearchRepository(
      results: [
        _message(
          id: 'image-2',
          type: ChatMessageType.image,
        ),
      ],
    );
    await tester.pumpWidget(
      _scope(
        const ChatSearchPage(
          conversationId: 'p2p:a1',
          initialTab: ChatSearchTabs.media,
        ),
        content: _FakeChatContentRepository(),
        search: search,
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'photo');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(search.requests.single.keyword, 'photo');
    expect(
      search.requests.single.types,
      {ChatMessageType.image, ChatMessageType.video},
    );
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });

  testWidgets('media tiles open the image and video preview routes', (
    tester,
  ) async {
    final media = [
      _message(id: 'image-1', type: ChatMessageType.image),
      _message(id: 'video-1', type: ChatMessageType.video),
    ];
    final router = GoRouter(
      initialLocation:
          '${UIKitRoutePaths.chatSearch}?${UIKitRouteParams.conversationId}=p2p:a1&${UIKitRouteParams.tab}=${ChatSearchTabs.media}',
      routes: [
        ...buildUIKitRoutes([chatSearchRoute]),
        GoRoute(
          path: UIKitRoutePaths.chatImage,
          name: UIKitRouteNames.chatImage,
          builder: (context, state) => Scaffold(
            body: Text(
              'image:${state.uri.queryParameters[UIKitRouteParams.messageId]}:${state.uri.queryParameters[UIKitRouteParams.conversationId]}',
            ),
          ),
        ),
        GoRoute(
          path: UIKitRoutePaths.chatVideo,
          name: UIKitRouteNames.chatVideo,
          builder: (context, state) => Scaffold(
            body: Text(
              'video:${state.uri.queryParameters[UIKitRouteParams.messageId]}:${state.uri.queryParameters[UIKitRouteParams.conversationId]}',
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(
          content: _FakeChatContentRepository(media: media),
        ),
        child: _wrapRouter(router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('chatSearchMediaTap-image-1')),
    );
    await tester.pumpAndSettle();
    expect(find.text('image:image-1:p2p:a1'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('chatSearchMediaTap-video-1')),
    );
    await tester.pumpAndSettle();
    expect(find.text('video:video-1:p2p:a1'), findsOneWidget);
  });

  testWidgets('tapping a message result returns its message id', (
    tester,
  ) async {
    final search = _FakeMessageSearchRepository(
      results: [
        _message(
          id: 'm3',
          type: ChatMessageType.text,
          text: 'the moving plan',
        ),
      ],
    );
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const _SearchHost()),
        ...buildUIKitRoutes([chatSearchRoute]),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: _overrides(
          content: _FakeChatContentRepository(),
          search: search,
          profile: _profile('Samantha Young'),
        ),
        child: _wrapRouter(router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'moving');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Samantha Young'));
    await tester.pumpAndSettle();
    expect(find.text('result:m3'), findsOneWidget);
  });
}

class _SearchHost extends StatefulWidget {
  const _SearchHost();

  @override
  State<_SearchHost> createState() => _SearchHostState();
}

class _SearchHostState extends State<_SearchHost> {
  String? _result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextButton(
            onPressed: () async {
              final result = await context.pushNamed<String>(
                UIKitRouteNames.chatSearch,
                queryParameters: {
                  UIKitRouteParams.conversationId: 'p2p:a1',
                },
              );
              if (mounted) {
                setState(() => _result = result);
              }
            },
            child: const Text('open search'),
          ),
          if (_result != null) Text('result:$_result'),
        ],
      ),
    );
  }
}

FriendProfile _profile(String name) {
  return FriendProfile(
    accountId: 'a1',
    alias: null,
    name: name,
    avatarUrl: null,
    birthday: null,
    mobile: null,
    email: null,
    signature: null,
    isFriend: true,
    isBlocked: false,
  );
}

ChatMessage _message({
  required String id,
  required ChatMessageType type,
  String? text,
  String? fileName,
  DateTime? timestamp,
  String senderId = 'a1',
}) {
  return ChatMessage(
    id: id,
    conversationId: 'p2p:a1',
    type: type,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: senderId,
    text: text,
    timestamp: timestamp ?? DateTime.now(),
    attachment: fileName == null ? null : ChatAttachment(fileName: fileName),
  );
}

List<Override> _overrides({
  ChatContentRepository? content,
  MessageSearchRepository? search,
  FriendProfile? profile,
}) {
  return [
    currentAccountIdProvider.overrideWith((ref) => 'me'),
    friendRepositoryProvider.overrideWithValue(
      _FakeFriendRepository(profile ?? _profile('Alice')),
    ),
    chatContentRepositoryProvider.overrideWithValue(
      content ?? _FakeChatContentRepository(),
    ),
    messageSearchRepositoryProvider.overrideWithValue(
      search ?? _FakeMessageSearchRepository(),
    ),
  ];
}

Widget _scope(
  Widget child, {
  ChatContentRepository? content,
  MessageSearchRepository? search,
  FriendProfile? profile,
}) {
  return ProviderScope(
    overrides: _overrides(
      content: content,
      search: search,
      profile: profile,
    ),
    child: _wrap(child),
  );
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      ChatKitLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: ChatKitLocalizations.supportedLocales,
    home: child,
  );
}

Widget _wrapRouter(GoRouter router) {
  return MaterialApp.router(
    routerConfig: router,
    locale: const Locale('en'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      ChatKitLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: ChatKitLocalizations.supportedLocales,
  );
}

class _FakeChatContentRepository implements ChatContentRepository {
  _FakeChatContentRepository({
    this.media = const [],
    this.documents = const [],
  });

  final List<ChatMessage> media;
  final List<ChatMessage> documents;

  @override
  Future<ChatMessagePage> loadMediaMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return ChatMessagePage(messages: media, hasMore: false);
  }

  @override
  Future<ChatMessagePage> loadDocumentMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return ChatMessagePage(messages: documents, hasMore: false);
  }
}

class _SearchRequest {
  const _SearchRequest({
    required this.keyword,
    required this.types,
    required this.pageToken,
    required this.source,
  });

  final String keyword;
  final Set<ChatMessageType> types;
  final String pageToken;
  final ChatSearchSource? source;
}

class _FakeMessageSearchRepository implements MessageSearchRepository {
  _FakeMessageSearchRepository({this.results = const []});

  final List<ChatMessage> results;
  final requests = <_SearchRequest>[];

  @override
  Future<ChatSearchResultPage> search({
    required String conversationId,
    required String keyword,
    Set<ChatMessageType> types = const <ChatMessageType>{},
    String pageToken = '',
    int limit = 50,
    ChatSearchSource? source,
  }) async {
    requests.add(
      _SearchRequest(
        keyword: keyword,
        types: types,
        pageToken: pageToken,
        source: source,
      ),
    );
    return ChatSearchResultPage(
      messages: results,
      hasMore: false,
      source: source ?? ChatSearchSource.local,
    );
  }
}

class _FakeFriendRepository implements FriendRepository {
  _FakeFriendRepository(this.profile);

  final FriendProfile profile;

  @override
  Future<FriendProfile> loadProfile(String accountId) async => profile;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
