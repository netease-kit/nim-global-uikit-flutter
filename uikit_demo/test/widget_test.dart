// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:conversation_kit/conversation_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:uikit_demo/uikit_demo.dart';

void main() {
  testWidgets('shows the three-tab demo shell', (tester) async {
    await tester.pumpWidget(_demoApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('会话'), findsWidgets);
    expect(find.text('联系人'), findsWidgets);
    expect(find.text('我的'), findsWidgets);
  });

  testWidgets('opens the conversation page with an empty state',
      (tester) async {
    await tester.pumpWidget(_demoApp(initialLocation: '/uikit/conversations'));
    await tester.pumpAndSettle();

    expect(find.text('聊天'), findsOneWidget);
    expect(find.text('暂无会话'), findsOneWidget);
  });

  testWidgets('uses the host page override from the demo entry',
      (tester) async {
    await tester.pumpWidget(
      _demoApp(
        initialLocation: '/uikit/chat?source=demo',
        pageOverrides: <String, GoRouterWidgetBuilder>{
          UIKitRouteNames.chat: (context, state) =>
              Text('客户聊天页:${state.uri.queryParameters['source']}'),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('客户聊天页:demo'), findsOneWidget);
  });

  testWidgets('opens the replacement page from its canonical path', (
    tester,
  ) async {
    await tester.pumpWidget(
      _demoApp(
        initialLocation: '/uikit/chat?source=direct',
        pageOverrides: <String, GoRouterWidgetBuilder>{
          UIKitRouteNames.chat: (context, state) =>
              Text('客户聊天页:${state.uri.queryParameters['source']}'),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('客户聊天页:direct'), findsOneWidget);
  });

  testWidgets('opens the contact search route', (tester) async {
    await tester.pumpWidget(_demoApp(initialLocation: '/uikit/search'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, '搜索'), findsOneWidget);
  });

  testWidgets('opens the message search page on the documents tab',
      (tester) async {
    await tester.pumpWidget(
      _demoApp(
        initialLocation:
            '/uikit/chat/search?conversationId=p2p:a1&tab=documents',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('文档'), findsOneWidget);
    expect(find.text('暂无文档'), findsOneWidget);
  });

  testWidgets('opens the message search page on the photos/videos tab',
      (tester) async {
    await tester.pumpWidget(
      _demoApp(
        initialLocation: '/uikit/chat/search?conversationId=p2p:a1&tab=media',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('图片/视频'), findsOneWidget);
    expect(find.text('暂无媒体'), findsOneWidget);
  });

  testWidgets('opens the add-friend target from the conversation menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      _demoApp(initialLocation: '/uikit/conversations'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('conversationPlusButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加好友'));
    await tester.pumpAndSettle();

    expect(find.text('搜索人员'), findsOneWidget);
  });

  testWidgets('opens the join-group search from the conversation menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      _demoApp(initialLocation: '/uikit/conversations'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('conversationPlusButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('加入群组'));
    await tester.pumpAndSettle();

    expect(find.text('搜索群组'), findsWidgets);
    expect(find.text('申请加入'), findsNothing);
  });

  testWidgets('applies dark mode to mounted module pages', (tester) async {
    final mode = ValueNotifier<ThemeMode>(ThemeMode.light);
    addTearDown(mode.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<ThemeMode>(
        valueListenable: mode,
        builder: (_, value, __) => _demoApp(themeMode: value),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    Scaffold conversationScaffold() => tester.widget<Scaffold>(
          find
              .descendant(
                of: find.byType(ConversationPage),
                matching: find.byType(Scaffold),
              )
              .first,
        );
    expect(conversationScaffold().backgroundColor, Colors.white);

    mode.value = ThemeMode.dark;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    // Let the post-frame palette refresh rebuild the mounted pages.
    await tester.pump();
    await tester.pump();

    expect(
      conversationScaffold().backgroundColor,
      UIKitTokens.defaultDark.background,
    );
  });

  testWidgets('applies the demo skin to mounted module pages', (tester) async {
    final skin = ValueNotifier<String>('default');
    addTearDown(skin.dispose);
    await tester.pumpWidget(
      ValueListenableBuilder<String>(
        valueListenable: skin,
        builder: (_, value, __) => _demoApp(
          themeMode: ThemeMode.light,
          skinId: value,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    Scaffold conversationScaffold() => tester.widget<Scaffold>(
          find
              .descendant(
                of: find.byType(ConversationPage),
                matching: find.byType(Scaffold),
              )
              .first,
        );
    expect(conversationScaffold().backgroundColor, Colors.white);

    skin.value = 'demo';
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump();

    expect(
      conversationScaffold().backgroundColor,
      UIKitTokens.demoLight.background,
    );

    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );
  });

  testWidgets('keeps system bar icons readable without an app bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      _demoApp(initialLocation: '/', themeMode: ThemeMode.light),
    );
    // The home shell keeps an ambient animation running, so settle by hand.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final regions = tester
        .widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .toList();
    expect(regions, isNotEmpty);
    for (final region in regions) {
      expect(region.value.statusBarIconBrightness, Brightness.dark);
      expect(region.value.systemStatusBarContrastEnforced, isFalse);
    }
  });
}

Widget _demoApp({
  Map<String, GoRouterWidgetBuilder> pageOverrides = const {},
  String initialLocation = '/',
  ThemeMode themeMode = ThemeMode.system,
  String skinId = 'default',
}) {
  return ProviderScope(
    overrides: [
      conversationRepositoryProvider.overrideWithValue(
        _FakeConversationRepository(),
      ),
      presenceRepositoryProvider.overrideWithValue(_FakePresenceRepository()),
      mentionStoreProvider.overrideWithValue(InMemoryMentionStore()),
      connectionRepositoryProvider
          .overrideWithValue(_FakeConnectionRepository()),
      connectionStatusProvider.overrideWith((ref) => true),
      chatContentRepositoryProvider.overrideWithValue(
        _FakeChatContentRepository(),
      ),
    ],
    child: UIKitDemoApp(
      locale: const Locale('zh'),
      initialLocation: initialLocation,
      themeMode: themeMode,
      skinId: skinId,
      pageOverrides: pageOverrides,
    ),
  );
}

class _FakeConversationRepository implements ConversationRepository {
  final _changes = StreamController<ConversationChange>.broadcast();
  final _unread = StreamController<int>.broadcast();

  @override
  Stream<ConversationChange> get changes => _changes.stream;

  @override
  Stream<int> get totalUnreadChanges => _unread.stream;

  @override
  Future<ConversationPageResult> loadPage({
    required int offset,
    required int limit,
  }) async {
    return const ConversationPageResult(items: [], offset: 0, finished: true);
  }

  @override
  Future<int> loadTotalUnread() async => 0;

  @override
  Future<void> enterConversation(String conversationId) async {}

  @override
  Future<void> leaveConversation(String conversationId) async {}

  @override
  Future<void> setPinned(String conversationId, bool pinned) async {}
  @override
  Future<ConversationSummary?> loadConversation(String conversationId) async =>
      null;

  @override
  Future<bool> isMuted(String conversationId) async => false;

  @override
  Future<void> setMuted(
    String conversationId,
    bool muted, {
    ConversationKind? kind,
  }) async {}

  @override
  Future<void> delete(
    String conversationId, {
    required bool clearMessages,
  }) async {}
}

class _FakePresenceRepository implements PresenceRepository {
  @override
  Map<String, bool> get cachedStatuses => const {};

  @override
  Stream<Map<String, bool>> get changes => const Stream.empty();

  @override
  Future<void> subscribe(Set<String> accountIds) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> dispose() async {}
}

class _FakeConnectionRepository implements ConnectionRepository {
  @override
  Stream<bool> get changes => const Stream.empty();

  @override
  Future<bool> isConnected() async => true;

  @override
  Future<void> dispose() async {}
}

class _FakeChatContentRepository implements ChatContentRepository {
  @override
  Future<ChatMessagePage> loadMediaMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return const ChatMessagePage(messages: [], hasMore: false);
  }

  @override
  Future<ChatMessagePage> loadDocumentMessages({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return const ChatMessagePage(messages: [], hasMore: false);
  }
}
