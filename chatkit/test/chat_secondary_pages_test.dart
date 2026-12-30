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

void main() {
  testWidgets('renders pinned messages with the pinned card layout',
      (tester) async {
    final message = _message();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pinRepositoryProvider.overrideWithValue(
            _FakePinRepository([message]),
          ),
          friendRepositoryProvider.overrideWithValue(
            _FakeFriendRepository(_profile()),
          ),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: _wrap(const PinPage(conversationId: 'p2p:a1')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mark'), findsOneWidget);
    expect(find.text('Pinned'), findsNothing);
    expect(find.text('Pinned messages'), findsNothing);
    expect(find.text('Pinned hello'), findsOneWidget);
    expect(find.text('Alice'), findsOneWidget);
  });

  testWidgets('renders favorite messages', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          favoriteRepositoryProvider.overrideWithValue(
            _FakeFavoriteRepository([
              FavoriteMessage(
                id: 'f1',
                message: _message(),
                createdAt: DateTime(2026),
              ),
            ]),
          ),
        ],
        child: _wrap(const FavoritePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pinned hello'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });

  testWidgets('tapping a pinned card returns the message id', (tester) async {
    final message = _message();
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const _PinHost()),
        ...buildUIKitRoutes([chatPinRoute]),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pinRepositoryProvider.overrideWithValue(
            _FakePinRepository([message]),
          ),
          friendRepositoryProvider.overrideWithValue(
            _FakeFriendRepository(_profile()),
          ),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open pin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pinned hello'));
    await tester.pumpAndSettle();
    expect(find.text('result:m1'), findsOneWidget);
  });
}

class _PinHost extends StatefulWidget {
  const _PinHost();

  @override
  State<_PinHost> createState() => _PinHostState();
}

class _PinHostState extends State<_PinHost> {
  String? _result;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TextButton(
            onPressed: () async {
              final result = await context.pushNamed<String>(
                UIKitRouteNames.chatPin,
                queryParameters: {
                  UIKitRouteParams.conversationId: 'p2p:a1',
                },
              );
              if (mounted) {
                setState(() => _result = result);
              }
            },
            child: const Text('open pin'),
          ),
          if (_result != null) Text('result:$_result'),
        ],
      ),
    );
  }
}

FriendProfile _profile() {
  return const FriendProfile(
    accountId: 'a1',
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

ChatMessage _message() {
  return ChatMessage(
    id: 'm1',
    conversationId: 'p2p:a1',
    type: ChatMessageType.text,
    direction: ChatMessageDirection.incoming,
    status: ChatMessageStatus.sent,
    senderId: 'a1',
    senderName: 'Alice',
    text: 'Pinned hello',
    timestamp: DateTime(2026),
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

class _FakePinRepository implements PinRepository {
  _FakePinRepository(this.messages);

  final List<ChatMessage> messages;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Stream<PinChange> get detailedChanges => const Stream.empty();

  @override
  Future<List<ChatMessage>> loadPinnedMessages(String conversationId) async {
    return messages;
  }

  @override
  Future<void> pin(String messageId) async {}

  @override
  Future<void> unpin(String messageId) async {}
}

class _FakeFavoriteRepository implements FavoriteRepository {
  _FakeFavoriteRepository(this.favorites);

  final List<FavoriteMessage> favorites;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<List<FavoriteMessage>> loadFavorites() async => favorites;

  @override
  Future<void> add(ChatMessage message) async {}

  @override
  Future<void> remove(FavoriteMessage favorite) async {}
}

class _FakeFriendRepository implements FriendRepository {
  _FakeFriendRepository(this.profile);

  final FriendProfile profile;

  @override
  Future<FriendProfile> loadProfile(String accountId) async => profile;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
