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

void main() {
  testWidgets('tapping outside the forward selector dismisses it',
      (tester) async {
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
            FakeFriendRepository(friends: const []),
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
        UIKitRouteParams.mode: ContactSelectorMode.forward.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.forward.name,
        UIKitRouteParams.maxSelection: '9',
      },
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('forward-bottom-sheet')), findsOneWidget);

    await tester.tap(find.text('Recent'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('forward-bottom-sheet')), findsOneWidget);

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('forward-bottom-sheet')), findsNothing);
  });
}
