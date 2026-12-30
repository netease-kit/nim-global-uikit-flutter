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
  testWidgets('friend profile shows presence, quick actions and block row', (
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(profile: profile),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(profile: profile),
          ),
          blacklistRepositoryProvider.overrideWithValue(
            FakeBlacklistRepository(const []),
          ),
          presenceRepositoryProvider.overrideWithValue(
            FakePresenceRepository(online: const {'a1'}),
          ),
          chatCallCapabilityProvider.overrideWithValue(_FakeCallCapability()),
          conversationIdServiceProvider
              .overrideWithValue(FakeConversationIdService()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: wrapContactPage(
          const FriendProfilePage(accountId: 'a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The new Figma board leaves the navigation title visually empty.
    expect(find.text('Contacts'), findsNothing);
    expect(find.text('Alice'), findsWidgets);
    // The phone number sits under the name and repeats in Basic Information.
    expect(find.text('123'), findsNWidgets(2));
    expect(find.text('hello'), findsOneWidget);
    expect(find.text('Basic Information'), findsOneWidget);
    expect(find.text('More action'), findsOneWidget);
    expect(find.text('Profile'), findsNothing);
    expect(find.text('Birthday'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('2000-01-01'), findsOneWidget);
    expect(find.text('a@b.com'), findsOneWidget);
    expect(find.text('Media'), findsOneWidget);
    expect(find.text('Documents'), findsOneWidget);
    expect(find.text('Mark'), findsOneWidget);
    expect(find.textContaining('photos'), findsNothing);
    expect(find.textContaining('files'), findsNothing);
    // Remark editing stays reachable from the overflow menu.
    expect(find.text('Edit remark'), findsNothing);
    // Quick actions of a friend with an injected call capability.
    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    // Destructive block row.
    expect(find.text('Block Alice'), findsOneWidget);

    final avatar = tester.widget<ContactAvatar>(find.byType(ContactAvatar));
    expect(avatar.showOnline, isTrue);
    expect(avatar.online, isTrue);

    // The Figma hero background sits behind the header and navigation bar.
    final background = tester.widget<Image>(
      find.byKey(const ValueKey('friend-profile-background-image')),
    );
    expect(
      (background.image as AssetImage).assetName,
      'assets/backgrounds/friend_profile_background.png',
    );
  });

  testWidgets('basic information stays visible when fields are empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      _profilePage(_profile(), FakeBlacklistRepository(const [])),
    );
    await tester.pumpAndSettle();

    expect(find.text('Basic Information'), findsOneWidget);
    expect(find.text('Birthday'), findsOneWidget);
    expect(find.text('Mobile'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('stranger profile shows the add friend page layout', (
    tester,
  ) async {
    const profile = FriendProfile(
      accountId: 'a1',
      alias: null,
      name: 'Bob',
      avatarUrl: null,
      birthday: null,
      mobile: null,
      email: null,
      signature: null,
      isFriend: false,
      isBlocked: false,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(profile: profile),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(profile: profile),
          ),
          blacklistRepositoryProvider.overrideWithValue(
            FakeBlacklistRepository(const []),
          ),
          presenceRepositoryProvider.overrideWithValue(
            FakePresenceRepository(online: const {'a1'}),
          ),
          chatCallCapabilityProvider.overrideWithValue(_FakeCallCapability()),
          conversationIdServiceProvider
              .overrideWithValue(FakeConversationIdService()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: wrapContactPage(
          const FriendProfilePage(accountId: 'a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Friend'), findsOneWidget);
    expect(find.byKey(const ValueKey('profile-add-friend-button')),
        findsOneWidget);
    // The add friend page only keeps the profile header and primary button.
    expect(find.text('Message'), findsNothing);
    expect(find.text('Basic Information'), findsNothing);
    expect(find.text('More action'), findsNothing);
    // Calls, in-chat search and remark only apply to friends.
    expect(find.text('Video'), findsNothing);
    expect(find.text('Audio'), findsNothing);
    expect(find.text('Search'), findsNothing);
    expect(find.text('Edit remark'), findsNothing);

    final avatar = tester.widget<ContactAvatar>(find.byType(ContactAvatar));
    // The detail page is the only surface that still reports presence.
    expect(avatar.showOnline, isTrue);
    expect(avatar.online, isTrue);
    expect(
      find.byKey(const ValueKey('friend-profile-background-image')),
      findsOneWidget,
    );
  });

  testWidgets('friend profile hides call tiles without an injected capability',
      (
    tester,
  ) async {
    const profile = FriendProfile(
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
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(profile: profile),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(profile: profile),
          ),
          blacklistRepositoryProvider.overrideWithValue(
            FakeBlacklistRepository(const []),
          ),
          presenceRepositoryProvider.overrideWithValue(
            FakePresenceRepository(),
          ),
          conversationIdServiceProvider
              .overrideWithValue(FakeConversationIdService()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: wrapContactPage(
          const FriendProfilePage(accountId: 'a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Message'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    // No host call capability means no call tiles.
    expect(find.text('Video'), findsNothing);
    expect(find.text('Audio'), findsNothing);
  });

  testWidgets('friend profile follows presence changes', (tester) async {
    const profile = FriendProfile(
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
    final presence = FakePresenceRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(profile: profile),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(profile: profile),
          ),
          blacklistRepositoryProvider.overrideWithValue(
            FakeBlacklistRepository(const []),
          ),
          presenceRepositoryProvider.overrideWithValue(presence),
          conversationIdServiceProvider
              .overrideWithValue(FakeConversationIdService()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: wrapContactPage(
          const FriendProfilePage(accountId: 'a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    ContactAvatar avatar() =>
        tester.widget<ContactAvatar>(find.byType(ContactAvatar));

    expect(avatar().showOnline, isTrue);
    expect(avatar().online, isFalse);

    presence.emit(const {'a1': true});
    await tester.pumpAndSettle();
    expect(avatar().online, isTrue);

    presence.emit(const {'a1': false});
    await tester.pumpAndSettle();
    expect(avatar().online, isFalse);
  });

  testWidgets('more action rows open search tabs and the pinned route',
      (tester) async {
    tester.view.physicalSize = const Size(402, 928);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    const profile = FriendProfile(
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
    final router = GoRouter(
      initialLocation: '${UIKitRoutePaths.contactProfile}?accountId=a1',
      routes: [
        ...buildUIKitRoutes([contactProfileRoute]),
        GoRoute(
          path: UIKitRoutePaths.chatSearch,
          name: UIKitRouteNames.chatSearch,
          builder: (context, state) => Scaffold(
            body: Text(
              'search:${state.uri.queryParameters[UIKitRouteParams.conversationId]}:${state.uri.queryParameters[UIKitRouteParams.tab] ?? ChatSearchTabs.messages}',
            ),
          ),
        ),
        GoRoute(
          path: UIKitRoutePaths.chatPin,
          name: UIKitRouteNames.chatPin,
          builder: (context, state) => Scaffold(
            body: Text(
              'pinned:${state.uri.queryParameters[UIKitRouteParams.conversationId]}',
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(profile: profile),
          ),
          userProfileRepositoryProvider.overrideWithValue(
            FakeUserProfileRepository(profile: profile),
          ),
          blacklistRepositoryProvider.overrideWithValue(
            FakeBlacklistRepository(const []),
          ),
          presenceRepositoryProvider.overrideWithValue(
            FakePresenceRepository(),
          ),
          conversationIdServiceProvider
              .overrideWithValue(FakeConversationIdService()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ContactKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ContactKitLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('search:p2p:a1:messages'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Media'));
    await tester.pumpAndSettle();
    expect(find.text('search:p2p:a1:media'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Documents'));
    await tester.pumpAndSettle();
    expect(find.text('search:p2p:a1:documents'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark'));
    await tester.pumpAndSettle();
    expect(find.text('pinned:p2p:a1'), findsOneWidget);
  });

  testWidgets('block row opens the Figma confirmation bottom sheet',
      (tester) async {
    final blacklist = FakeBlacklistRepository(const []);
    await tester.pumpWidget(_profilePage(_profile(), blacklist));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block Alice'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Block Alice ?'), findsOneWidget);
    expect(find.text('Block'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.textContaining('You will no longer receive'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(ContactAvatar),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(blacklist.users, isEmpty);
  });

  testWidgets('confirming block dispatches the blacklist request',
      (tester) async {
    final blacklist = FakeBlacklistRepository(const []);
    await tester.pumpWidget(_profilePage(_profile(), blacklist));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block Alice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Block'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(blacklist.users.map((user) => user.accountId), ['a1']);
  });

  testWidgets('unblock uses the same confirmation sheet', (tester) async {
    final blacklist = FakeBlacklistRepository([
      const BlockedUser(accountId: 'a1', title: 'Alice', avatarUrl: null),
    ]);
    await tester.pumpWidget(
      _profilePage(_profile(isBlocked: true), blacklist),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unblock Alice'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Unblock Alice ?'), findsOneWidget);
    expect(find.text('Unblock'), findsOneWidget);

    await tester.tap(find.text('Unblock'));
    await tester.pumpAndSettle();
    expect(blacklist.users, isEmpty);
  });
}

FriendProfile _profile({bool isBlocked = false}) {
  return FriendProfile(
    accountId: 'a1',
    alias: null,
    name: 'Alice',
    avatarUrl: null,
    birthday: null,
    mobile: null,
    email: null,
    signature: null,
    isFriend: true,
    isBlocked: isBlocked,
  );
}

Widget _profilePage(FriendProfile profile, BlacklistRepository blacklist) {
  return ProviderScope(
    overrides: [
      friendRepositoryProvider.overrideWithValue(
        FakeFriendRepository(profile: profile),
      ),
      userProfileRepositoryProvider.overrideWithValue(
        FakeUserProfileRepository(profile: profile),
      ),
      blacklistRepositoryProvider.overrideWithValue(blacklist),
      presenceRepositoryProvider.overrideWithValue(FakePresenceRepository()),
      chatCallCapabilityProvider.overrideWithValue(_FakeCallCapability()),
      conversationIdServiceProvider
          .overrideWithValue(FakeConversationIdService()),
      currentAccountIdProvider.overrideWith((ref) => 'me'),
    ],
    child: wrapContactPage(const FriendProfilePage(accountId: 'a1')),
  );
}

class _FakeCallCapability implements ChatCallCapability {
  @override
  bool get isAvailable => true;

  @override
  Future<void> startVideoCall(String conversationId) async {}

  @override
  Future<void> startVoiceCall(String conversationId) async {}
}
