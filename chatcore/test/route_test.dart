// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  test('selects a host override for the matching route', () {
    final routes = buildUIKitRoutes(
      [
        UIKitRouteDefinition(
          name: 'uikit.example',
          path: '/uikit/example',
          defaultBuilder: (context, state) => const Text('default'),
        ),
      ],
      pageOverrides: <String, GoRouterWidgetBuilder>{
        'uikit.example': (context, state) => const Text('override'),
      },
    );

    expect(routes.single.name, 'uikit.example');
    expect(routes.single.path, '/uikit/example');
  });

  testWidgets('renders the selected host override', (tester) async {
    final router = GoRouter(
      initialLocation: '/uikit/example',
      routes: <RouteBase>[
        ...buildUIKitRoutes(
          [
            UIKitRouteDefinition(
              name: 'uikit.example',
              path: '/uikit/example',
              defaultBuilder: (context, state) => const Text('default'),
            ),
          ],
          pageOverrides: <String, GoRouterWidgetBuilder>{
            'uikit.example': (context, state) => const Text('override'),
          },
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('override'), findsOneWidget);
    expect(find.text('default'), findsNothing);
  });

  test('rejects duplicate names, paths, and unknown overrides', () {
    final first = UIKitRouteDefinition(
      name: 'uikit.one',
      path: '/uikit/One',
      defaultBuilder: (context, state) => const SizedBox.shrink(),
    );
    final duplicateName = UIKitRouteDefinition(
      name: 'uikit.one',
      path: '/uikit/two',
      defaultBuilder: (context, state) => const SizedBox.shrink(),
    );
    final duplicatePath = UIKitRouteDefinition(
      name: 'uikit.two',
      path: '/uikit/one',
      defaultBuilder: (context, state) => const SizedBox.shrink(),
    );

    expect(
      () => buildUIKitRoutes([first, duplicateName]),
      throwsArgumentError,
    );
    expect(
      () => buildUIKitRoutes([first, duplicatePath]),
      throwsArgumentError,
    );
    expect(
      () => buildUIKitRoutes(
        [first],
        pageOverrides: <String, GoRouterWidgetBuilder>{
          'uikit.unknown': (context, state) => const SizedBox.shrink(),
        },
      ),
      throwsArgumentError,
    );
  });

  testWidgets('forwards path and query parameters to the selected builder', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/uikit/item/42?source=test',
      routes: <RouteBase>[
        ...buildUIKitRoutes(
          [
            UIKitRouteDefinition(
              name: 'uikit.item',
              path: '/uikit/item/:id',
              defaultBuilder: (context, state) => const Text('default'),
            ),
          ],
          pageOverrides: <String, GoRouterWidgetBuilder>{
            'uikit.item': (context, state) => Text(
                  '${state.pathParameters['id']}:${state.uri.queryParameters['source']}',
                ),
          },
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    expect(find.text('42:test'), findsOneWidget);
  });
}
