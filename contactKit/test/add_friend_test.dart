// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('searches by account id and opens the friend profile', (
    tester,
  ) async {
    const profile = FriendProfile(
      accountId: 'a1',
      alias: null,
      name: 'Alice',
      avatarUrl: null,
      birthday: '2000-01-01',
      mobile: '123',
      email: 'a@b.com',
      signature: 'hello',
      isFriend: true,
      isBlocked: false,
    );
    final userRepository = FakeUserProfileRepository(profile: profile);
    final friendRepository = FakeFriendRepository(profile: profile);
    await tester.pumpWidget(
      _searchApp(
        userRepository: userRepository,
        friendRepository: friendRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Search People'), findsOneWidget);
    final backRect = tester.getRect(
      find.byKey(const ValueKey('people-search-back')),
    );
    final titleRect = tester.getRect(find.text('Search People'));
    expect(backRect.right, lessThan(titleRect.left));

    await tester.enterText(
      find.byKey(const ValueKey('people-search-field')),
      'a1',
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(userRepository.searchQueries, isEmpty);

    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(userRepository.searchQueries, ['a1']);
    expect(find.byKey(const ValueKey('people-search-result-a1')), findsNothing);
    expect(find.text('Basic Information'), findsOneWidget);
    expect(find.text('More action'), findsOneWidget);
  });

  testWidgets('non-friend result opens the add friend page and sends a request',
      (tester) async {
    const profile = FriendProfile(
      accountId: 'a1',
      alias: null,
      name: 'Bob',
      avatarUrl: null,
      birthday: null,
      mobile: '123',
      email: null,
      signature: 'hi',
      isFriend: false,
      isBlocked: true,
    );
    final friendRepository = FakeFriendRepository(profile: profile);
    final blacklist = FakeBlacklistRepository(const [
      BlockedUser(accountId: 'a1', title: 'Bob', avatarUrl: null),
    ]);
    await tester.pumpWidget(
      _searchApp(
        userRepository: FakeUserProfileRepository(profile: profile),
        friendRepository: friendRepository,
        blacklist: blacklist,
      ),
    );
    await tester.pumpAndSettle();

    await _submitPeopleSearch(tester, 'a1');
    expect(
        find.byKey(const ValueKey('people-search-add-friend')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('people-search-add-friend')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('profile-add-friend-button')),
      findsOneWidget,
    );
    expect(find.text('Add Friend'), findsOneWidget);
    expect(find.text('Bob'), findsOneWidget);
    expect(find.text('Basic Information'), findsNothing);
    expect(find.text('More action'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('profile-add-friend-button')));
    await tester.pumpAndSettle();
    expect(blacklist.users, isEmpty);
    expect(friendRepository.addedAccountIds, ['a1']);
    expect(find.text('Friend request sent'), findsOneWidget);
  });

  testWidgets('shows the not found and search failure states', (tester) async {
    await tester.pumpWidget(
      _searchApp(
        userRepository: FakeUserProfileRepository(),
        friendRepository: FakeFriendRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await _submitPeopleSearch(tester, 'missing');
    expect(find.text('User not found'), findsOneWidget);

    final failing = FakeUserProfileRepository(
      searchError: const ContactException(-1, 'failed'),
    );
    await tester.pumpWidget(
      _searchApp(
        userRepository: failing,
        friendRepository: FakeFriendRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await _submitPeopleSearch(tester, 'a1');
    expect(find.text('Search failed'), findsOneWidget);
  });

  testWidgets('searching the current account id opens my profile', (
    tester,
  ) async {
    const profile = FriendProfile(
      accountId: 'me',
      alias: null,
      name: 'Myself',
      avatarUrl: null,
      birthday: null,
      mobile: null,
      email: null,
      signature: null,
      isFriend: false,
      isBlocked: false,
    );
    await tester.pumpWidget(
      _searchApp(
        userRepository: FakeUserProfileRepository(profile: profile),
        friendRepository: FakeFriendRepository(profile: profile),
      ),
    );
    await tester.pumpAndSettle();
    await _submitPeopleSearch(tester, 'me');
    expect(
        find.byKey(const ValueKey('people-search-add-friend')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('people-search-result-me')));
    await tester.pumpAndSettle();
    expect(find.text('My Profile'), findsOneWidget);
  });

  testWidgets('contacts header entry opens the people search page', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) => const ContactHomePage(),
        ),
        ...buildUIKitRoutes([addFriendRoute]),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(FakeFriendRepository()),
          verificationRepositoryProvider.overrideWithValue(
            FakeVerificationRepository(),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(),
          ),
          presenceRepositoryProvider.overrideWithValue(
            FakePresenceRepository(),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ContactKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ContactKitLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('contacts-add-button')));
    await tester.pumpAndSettle();
    expect(find.text('Search People'), findsOneWidget);
  });

  testWidgets('contacts new contacts entry opens the people search page', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) => const ContactHomePage(),
        ),
        ...buildUIKitRoutes([addFriendRoute]),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(FakeFriendRepository()),
          verificationRepositoryProvider.overrideWithValue(
            FakeVerificationRepository(),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(),
          ),
          presenceRepositoryProvider.overrideWithValue(
            FakePresenceRepository(),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ContactKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ContactKitLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Contacts'));
    await tester.pumpAndSettle();
    expect(find.text('Search People'), findsOneWidget);
  });
}

Future<void> _submitPeopleSearch(WidgetTester tester, String value) async {
  await tester.enterText(
    find.byKey(const ValueKey('people-search-field')),
    value,
  );
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

Widget _searchApp({
  required FakeUserProfileRepository userRepository,
  required FakeFriendRepository friendRepository,
  FakeBlacklistRepository? blacklist,
}) {
  final router = GoRouter(
    initialLocation: UIKitRoutePaths.addFriend,
    routes: buildUIKitRoutes([
      addFriendRoute,
      contactProfileRoute,
      myProfileRoute,
    ]),
  );
  return ProviderScope(
    overrides: [
      userProfileRepositoryProvider.overrideWithValue(userRepository),
      friendRepositoryProvider.overrideWithValue(friendRepository),
      blacklistRepositoryProvider.overrideWithValue(
        blacklist ?? FakeBlacklistRepository(const []),
      ),
      presenceRepositoryProvider.overrideWithValue(FakePresenceRepository()),
      conversationIdServiceProvider.overrideWithValue(
        FakeConversationIdService(),
      ),
      currentAccountIdProvider.overrideWith((ref) => 'me'),
    ],
    child: MaterialApp.router(
      locale: const Locale('en'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ContactKitLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: ContactKitLocalizations.supportedLocales,
      routerConfig: router,
    ),
  );
}
