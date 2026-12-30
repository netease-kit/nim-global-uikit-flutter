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
  testWidgets('shows the shared glass header and avatar team rows', (
    tester,
  ) async {
    final repository = FakeTeamRepository(
      teams: const [
        TeamSummary(
          teamId: 't1',
          name: 'Skyward Navigator',
          avatarUrl: null,
        ),
        TeamSummary(
          teamId: 't2',
          name: 'Design Squad',
          avatarUrl: null,
        ),
      ],
    );
    await tester.pumpWidget(_teamListApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('My Groups'), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const ValueKey('team-list-back')), findsOneWidget);
    expect(find.text('Skyward Navigator'), findsOneWidget);
    expect(find.text('Design Squad'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);

    final backRect =
        tester.getRect(find.byKey(const ValueKey('team-list-back')));
    expect(backRect.height, 44);
    final rowRect =
        tester.getRect(find.byKey(const ValueKey('team-list-item-t1')));
    expect(rowRect.height, 64);
    expect(
      find.byKey(const ValueKey('team-list-profile-t1')),
      findsOneWidget,
    );
  });

  testWidgets('tapping a team row opens the group chat', (tester) async {
    final repository = FakeTeamRepository(
      teams: const [
        TeamSummary(teamId: 't1', name: 'Skyward Navigator', avatarUrl: null),
      ],
    );
    await tester.pumpWidget(_teamListApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('team-list-item-t1')));
    await tester.pumpAndSettle();

    expect(find.text('chat:team:t1:team'), findsOneWidget);
  });

  testWidgets('the info action opens the team profile', (tester) async {
    final repository = FakeTeamRepository(
      teams: const [
        TeamSummary(teamId: 't1', name: 'Skyward Navigator', avatarUrl: null),
      ],
    );
    await tester.pumpWidget(_teamListApp(repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('team-list-profile-t1')));
    await tester.pumpAndSettle();

    expect(find.text('profile:t1'), findsOneWidget);
  });

  testWidgets('shows the empty state when no team has joined', (tester) async {
    await tester.pumpWidget(_teamListApp(FakeTeamRepository()));
    await tester.pumpAndSettle();

    expect(find.text('No groups yet'), findsOneWidget);
    expect(find.text('My Groups'), findsOneWidget);
  });
}

Widget _teamListApp(FakeTeamRepository repository) {
  final router = GoRouter(
    initialLocation: UIKitRoutePaths.contactTeams,
    routes: <RouteBase>[
      ...buildUIKitRoutes([
        contactTeamsRoute,
      ]),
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
      GoRoute(
        path: UIKitRoutePaths.contactTeamProfile,
        name: UIKitRouteNames.contactTeamProfile,
        builder: (context, state) => Scaffold(
          body: Text(
            'profile:${state.uri.queryParameters[UIKitRouteParams.teamId]}',
          ),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ProviderScope(
    overrides: [
      teamRepositoryProvider.overrideWithValue(repository),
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
