// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:contact_kit/src/selector_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fakes.dart';

const _friends = <FriendSummary>[
  FriendSummary(accountId: 'a1', title: 'Aisha Patel', avatarUrl: null),
  FriendSummary(accountId: 'a2', title: 'Alice Turner', avatarUrl: null),
  FriendSummary(accountId: 'a3', title: 'Bob Johnson', avatarUrl: null),
];

void main() {
  testWidgets('the add-member selector shows the member title and Done', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    ContactSelectionResult? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(friends: _friends),
          ),
          connectionStatusProvider.overrideWith((ref) => true),
        ],
        child: wrapContactPage(
          ContactSelectorPage(
            request: const ContactSelectorRequest(
              mode: ContactSelectorMode.multiple,
              tabs: ContactSelectorTabs.friends,
              maxSelection: 5,
              excludedAccountIds: {'a2'},
            ),
            presentation: ContactSelectorPresentation.groupMemberAdd,
            onConfirm: (value) async => result = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Member 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-selector-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('group-selector-create')), findsNothing);
    expect(find.text('Alice Turner'), findsNothing);
    expect(find.text('Aisha Patel'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Bob');
    await tester.pump();
    expect(find.text('Bob Johnson'), findsOneWidget);
    expect(find.text('Aisha Patel'), findsNothing);
    final highlighted = tester.widget<Text>(find.text('Bob Johnson'));
    final textSpan = highlighted.textSpan! as TextSpan;
    expect(
      textSpan.children!.whereType<TextSpan>().any(
            (span) => span.style?.color == ContactTheme.brand,
          ),
      isTrue,
    );

    await tester.tap(find.byKey(const ValueKey('group-member-friend:a3')));
    await tester.pumpAndSettle();
    expect(find.text('Add Member 1'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('group-selected-friend:a3')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('group-selector-done')));
    await tester.pumpAndSettle();
    expect(result?.accountIds, ['a3']);
  });

  testWidgets('the selector route opens the add-member presentation', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) =>
              const Scaffold(body: Text('Chat background')),
        ),
        ...buildUIKitRoutes([contactSelectorRoute]),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(friends: _friends),
          ),
          teamRepositoryProvider.overrideWithValue(
            FakeTeamRepository(teams: const []),
          ),
          selectorRecentProvider.overrideWith((ref) async => const []),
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

    router.pushNamed(
      UIKitRouteNames.contactSelector,
      queryParameters: {
        UIKitRouteParams.mode: ContactSelectorMode.multiple.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.friends.name,
        UIKitRouteParams.presentation:
            ContactSelectorPresentation.groupMemberAdd.name,
        UIKitRouteParams.maxSelection: '5',
        UIKitRouteParams.excluded: 'a2',
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('Add Member 0'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-selector-done')), findsOneWidget);
    expect(find.text('Select Members'), findsNothing);
    expect(find.text('Alice Turner'), findsNothing);
    expect(find.text('Aisha Patel'), findsOneWidget);
  });
}
