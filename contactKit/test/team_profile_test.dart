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

const _owner = FriendProfile(
  accountId: 'owner1',
  alias: null,
  name: 'Emma Aisha',
  avatarUrl: null,
  birthday: null,
  mobile: null,
  email: null,
  signature: null,
  isFriend: false,
  isBlocked: false,
);

void main() {
  testWidgets('shows group info, owner and the join request action', (
    tester,
  ) async {
    final repository = FakeTeamRepository(profile: _team());
    await tester.pumpWidget(_profileApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Skyward Navigator'), findsOneWidget);
    expect(find.text('GroupID: t1'), findsOneWidget);
    expect(find.text('A group for navigation lovers.'), findsOneWidget);
    expect(find.text('Emma Aisha'), findsOneWidget);
    expect(find.text('Group Owner'), findsOneWidget);
    expect(find.text('Join Group Request'), findsOneWidget);
    expect(find.text('Chat'), findsNothing);
    expect(find.byKey(const ValueKey('team-profile-back')), findsOneWidget);

    final background = tester.widget<Image>(
      find.byKey(const ValueKey('team-profile-background-image')),
    );
    expect(
      (background.image as AssetImage).assetName,
      'assets/backgrounds/friend_profile_background.png',
    );
  });

  testWidgets('submitting the request shows the sent message', (tester) async {
    final repository = FakeTeamRepository(profile: _team());
    await tester.pumpWidget(_profileApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('team-profile-action')));
    await tester.pumpAndSettle();

    expect(repository.appliedTeamIds, ['t1']);
    expect(find.text('Request sent'), findsOneWidget);
  });

  testWidgets('the join action bar spans the full width to the bottom edge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _profileApp(FakeTeamRepository(profile: _team())),
    );
    await tester.pumpAndSettle();

    final bar = tester.widget<ColoredBox>(
      find.byKey(const ValueKey('team-profile-action-bar')),
    );
    expect(bar.color, ContactTheme.panelBackground);
    final barRect =
        tester.getRect(find.byKey(const ValueKey('team-profile-action-bar')));
    expect(barRect.left, 0);
    expect(barRect.right, 402);
    expect(barRect.bottom, 874);

    final buttonRect =
        tester.getRect(find.byKey(const ValueKey('team-profile-action')));
    expect(buttonRect.left, 20);
    expect(buttonRect.right, 382);
    expect(buttonRect.height, 40);

    final button = tester.widget<FilledButton>(
      find.byKey(const ValueKey('team-profile-action')),
    );
    expect(
      button.style?.backgroundColor?.resolve(const <WidgetState>{}),
      ContactTheme.brand,
    );
  });

  testWidgets('a free-join request opens the group chat', (tester) async {
    final repository = FakeTeamRepository(
      profile: _team(),
      joinOutcome: TeamJoinOutcome.joined,
    );
    await tester.pumpWidget(_profileApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('team-profile-action')));
    await tester.pumpAndSettle();

    expect(repository.appliedTeamIds, ['t1']);
    expect(find.text('chat:team:t1:team'), findsOneWidget);
  });

  testWidgets('a joined group shows the chat action instead', (tester) async {
    final repository = FakeTeamRepository(profile: _team(isJoined: true));
    await tester.pumpWidget(_profileApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Chat'), findsOneWidget);
    expect(find.text('Join Group Request'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('team-profile-action')));
    await tester.pumpAndSettle();

    expect(repository.appliedTeamIds, isEmpty);
    expect(find.text('chat:team:t1:team'), findsOneWidget);
  });

  testWidgets('an invalid group shows the unavailable message', (
    tester,
  ) async {
    final repository = FakeTeamRepository(
      profile: _team(isValid: false),
    );
    await tester.pumpWidget(_profileApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('This group is no longer available.'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-profile-action')), findsNothing);
  });

  testWidgets('failed requests shows the operation error', (tester) async {
    final repository = FakeTeamRepository(
      profile: _team(),
      applyError: const ContactException(-1, 'failed'),
    );
    await tester.pumpWidget(_profileApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('team-profile-action')));
    await tester.pumpAndSettle();

    expect(find.text('Operation failed'), findsOneWidget);
  });

  testWidgets('a missing group shows the not found state and retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      _profileApp(FakeTeamRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Group not found'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}

TeamProfile _team({
  bool isJoined = false,
  bool isValid = true,
}) {
  return TeamProfile(
    teamId: 't1',
    name: 'Skyward Navigator',
    avatarUrl: null,
    intro: 'A group for navigation lovers.',
    ownerAccountId: 'owner1',
    memberCount: 24,
    isValid: isValid,
    isJoined: isJoined,
  );
}

Widget _profileApp(FakeTeamRepository repository) {
  final router = GoRouter(
    initialLocation: '${UIKitRoutePaths.contactTeamProfile}?'
        '${UIKitRouteParams.teamId}=t1',
    routes: <RouteBase>[
      ...buildUIKitRoutes([contactTeamProfileRoute]),
      GoRoute(
        path: UIKitRoutePaths.chat,
        name: UIKitRouteNames.chat,
        builder: (context, state) => Scaffold(
          body: Text(
            'chat:${state.uri.queryParameters[UIKitRouteParams.conversationId]}:'
            '${state.uri.queryParameters[UIKitRouteParams.conversationType]}',
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [
      teamRepositoryProvider.overrideWithValue(repository),
      userProfileRepositoryProvider.overrideWithValue(
        FakeUserProfileRepository(profile: _owner),
      ),
      conversationIdServiceProvider.overrideWithValue(
        FakeConversationIdService(),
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
  );
}
