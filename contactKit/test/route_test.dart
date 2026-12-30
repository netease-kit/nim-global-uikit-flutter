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

import 'package:contact_kit/src/selector_providers.dart';
import 'support/fakes.dart';

void main() {
  test('contact routes have unique names and paths', () {
    final routes = buildUIKitRoutes([
      contactEntryRoute,
      contactVerificationRoute,
      addFriendRoute,
      contactBlacklistRoute,
      contactProfileRoute,
      contactTeamsRoute,
      contactTeamProfileRoute,
      joinGroupRoute,
      discussionGroupRoute,
      advancedGroupRoute,
      contactSelectorRoute,
      contactSearchRoute,
      myProfileRoute,
    ]);

    expect(routes, hasLength(13));
    expect(
      routes.map((route) => route.name).toSet(),
      hasLength(13),
    );
    expect(
      routes.map((route) => route.path.toLowerCase()).toSet(),
      hasLength(13),
    );
  });

  testWidgets(
      'opens the forward selector as a bottom sheet over the current page', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(
            body: Text('Chat background'),
          ),
        ),
        ...buildUIKitRoutes([contactSelectorRoute]),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(
              friends: const [
                FriendSummary(
                  accountId: 'a1',
                  title: 'Alice Turner',
                  avatarUrl: null,
                ),
              ],
            ),
          ),
          teamRepositoryProvider.overrideWithValue(
            FakeTeamRepository(
              teams: const [
                TeamSummary(teamId: 't1', name: 'Groups', avatarUrl: null),
              ],
            ),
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
        UIKitRouteParams.mode: ContactSelectorMode.forward.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.forward.name,
        UIKitRouteParams.maxSelection: '9',
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('Chat background', skipOffstage: false), findsOneWidget);
    expect(find.text('Recent', skipOffstage: false), findsOneWidget);
    expect(find.text('Friends', skipOffstage: false), findsOneWidget);
    expect(find.text('Groups', skipOffstage: false), findsOneWidget);
    expect(find.text('Send', skipOffstage: false), findsOneWidget);
    expect(find.text('Select Contacts', skipOffstage: false), findsNothing);

    final initialSheetRect = tester.getRect(
      find.byKey(const ValueKey('forward-bottom-sheet')),
    );
    expect(initialSheetRect.top, greaterThan(0));
    expect(
      initialSheetRect.height,
      lessThan(tester.view.physicalSize.height / tester.view.devicePixelRatio),
    );
    final initialSheetMaterial = tester.widget<Material>(
      find.byKey(const ValueKey('forward-bottom-sheet')),
    );
    expect(
      initialSheetMaterial.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(20)),
    );

    await tester.tap(find.text('Friends', skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alice Turner', skipOffstage: false));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('forward-selected-friend:a1')),
        findsOneWidget);
    expect(
      find.byKey(const ValueKey('forward-selected-chevron')),
      findsOneWidget,
    );
    expect(find.text('Write a message', skipOffstage: false), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('forward-selected-summary')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Selected 1', skipOffstage: false), findsOneWidget);
    expect(
      find.byKey(const ValueKey('forward-selected-list-item-friend:a1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('forward-selected-list-done')),
      findsOneWidget,
    );
    final selectedListSheetRect = tester.getRect(
      find.byKey(const ValueKey('forward-bottom-sheet')),
    );
    expect(selectedListSheetRect, initialSheetRect);
    expect(selectedListSheetRect.top, greaterThan(0));
    final selectedListSheetMaterial = tester.widget<Material>(
      find.byKey(const ValueKey('forward-bottom-sheet')),
    );
    expect(
      selectedListSheetMaterial.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(20)),
    );
    await tester.tap(
      find.byKey(const ValueKey('forward-selected-list-back')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Write a message', skipOffstage: false), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a message'),
      'Please take a look',
    );
    expect(
        find.text('Please take a look', skipOffstage: false), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    router.pushNamed(
      UIKitRouteNames.contactSelector,
      queryParameters: {
        UIKitRouteParams.mode: ContactSelectorMode.multiple.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.friends.name,
        UIKitRouteParams.maxSelection: '9',
      },
    );
    await tester.pumpAndSettle();

    expect(find.text('Select Contacts', skipOffstage: false), findsOneWidget);
    expect(find.text('Send', skipOffstage: false), findsNothing);
    expect(find.text('Confirm (0/9)', skipOffstage: false), findsOneWidget);
  });
  testWidgets('returns the selected conversations and comment', (tester) async {
    ContactSelectionResult? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(
              friends: const [
                FriendSummary(
                  accountId: 'a1',
                  title: 'Alice Turner',
                  avatarUrl: null,
                ),
              ],
            ),
          ),
          conversationIdServiceProvider.overrideWithValue(
            FakeConversationIdService(),
          ),
          connectionStatusProvider.overrideWith((ref) => true),
          selectorRecentProvider.overrideWith((ref) async => const []),
        ],
        child: wrapContactPage(
          ContactSelectorPage(
            request: const ContactSelectorRequest(
              mode: ContactSelectorMode.forward,
              tabs: ContactSelectorTabs.forward,
              maxSelection: 9,
            ),
            onConfirm: (value) async => result = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Friends'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alice Turner'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a message'),
      'Please take a look',
    );
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();

    expect(result?.conversationIds, ['p2p:a1']);
    expect(result?.comment, 'Please take a look');
  });
}
