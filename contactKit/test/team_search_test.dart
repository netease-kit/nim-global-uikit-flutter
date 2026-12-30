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
  testWidgets('searches a group by team id only after submitting', (
    tester,
  ) async {
    final repository = FakeTeamRepository(profile: _team());
    await tester.pumpWidget(_searchApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Search Group'), findsWidgets);
    expect(find.byKey(const ValueKey('team-search-back')), findsOneWidget);
    expect(repository.searchQueries, isEmpty);

    await _enterQuery(tester, 't1');
    await tester.pump(const Duration(milliseconds: 600));
    expect(repository.searchQueries, isEmpty);
    expect(find.text('Skyward Navigator'), findsNothing);

    await _submit(tester);
    expect(repository.searchQueries, ['t1']);
    expect(find.text('Skyward Navigator'), findsOneWidget);
    expect(find.text('GroupID: t1'), findsOneWidget);
    expect(find.text('Request'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('team-search-request-t1')),
      findsOneWidget,
    );
  });

  testWidgets('the request pill opens the group application page', (
    tester,
  ) async {
    final repository = FakeTeamRepository(profile: _team());
    await tester.pumpWidget(_searchApp(repository));
    await tester.pumpAndSettle();

    await _enterQuery(tester, 't1');
    await _submit(tester);

    await tester.tap(find.byKey(const ValueKey('team-search-request-t1')));
    await tester.pumpAndSettle();

    expect(find.text('Join Group Request'), findsOneWidget);
    expect(find.text('GroupID: t1'), findsOneWidget);
    expect(find.text('Skyward Navigator'), findsOneWidget);
    expect(find.text('Emma Aisha'), findsOneWidget);
    expect(find.text('Group Owner'), findsOneWidget);
  });

  testWidgets('tapping a result opens the application page when not joined', (
    tester,
  ) async {
    final repository = FakeTeamRepository(profile: _team());
    await tester.pumpWidget(_searchApp(repository));
    await tester.pumpAndSettle();

    await _enterQuery(tester, 't1');
    await _submit(tester);

    await tester.tap(find.byKey(const ValueKey('team-search-result-t1')));
    await tester.pumpAndSettle();

    expect(find.text('Join Group Request'), findsOneWidget);
    expect(find.text('Group Owner'), findsOneWidget);
  });

  testWidgets('a joined group hides the request pill and opens the chat', (
    tester,
  ) async {
    final repository = FakeTeamRepository(
      profile: _team(isJoined: true),
    );
    await tester.pumpWidget(_searchApp(repository));
    await tester.pumpAndSettle();

    await _enterQuery(tester, 't1');
    await _submit(tester);

    expect(find.text('Request'), findsNothing);
    expect(
      find.byKey(const ValueKey('team-search-request-t1')),
      findsNothing,
    );

    await tester.tap(find.byKey(const ValueKey('team-search-result-t1')));
    await tester.pumpAndSettle();

    expect(find.text('chat:team:t1:team'), findsOneWidget);
  });

  testWidgets('shows the not found, invalid and search failure states', (
    tester,
  ) async {
    await tester.pumpWidget(
      _searchApp(FakeTeamRepository()),
    );
    await tester.pumpAndSettle();
    await _enterQuery(tester, 'missing');
    await _submit(tester);
    expect(find.text('Group not found'), findsOneWidget);

    await tester.pumpWidget(
      _searchApp(FakeTeamRepository(profile: _team(isValid: false))),
    );
    await tester.pumpAndSettle();
    await _enterQuery(tester, 't1');
    await _submit(tester);
    expect(find.text('This group is no longer available.'), findsOneWidget);

    await tester.pumpWidget(
      _searchApp(
        FakeTeamRepository(
          searchError: const ContactException(-1, 'failed'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _enterQuery(tester, 't1');
    await _submit(tester);
    expect(find.text('Search failed'), findsOneWidget);
  });

  testWidgets('the clear button resets the query and the result', (
    tester,
  ) async {
    final repository = FakeTeamRepository(profile: _team());
    await tester.pumpWidget(_searchApp(repository));
    await tester.pumpAndSettle();

    await _enterQuery(tester, 't1');
    await _submit(tester);
    expect(find.text('Skyward Navigator'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('team-search-clear')));
    await tester.pumpAndSettle();

    expect(find.text('Skyward Navigator'), findsNothing);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('team-search-field')),
    );
    expect(field.controller?.text, isEmpty);
  });
}

Future<void> _enterQuery(WidgetTester tester, String value) async {
  await tester.enterText(
    find.byKey(const ValueKey('team-search-field')),
    value,
  );
  await tester.pump();
}

Future<void> _submit(WidgetTester tester) async {
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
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

Widget _searchApp(FakeTeamRepository repository) {
  final router = GoRouter(
    initialLocation: UIKitRoutePaths.joinGroup,
    routes: <RouteBase>[
      ...buildUIKitRoutes([
        joinGroupRoute,
        contactTeamProfileRoute,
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
