// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:conversation_kit/l10n/generated/conversation_kit_localizations.dart';
import 'package:conversation_kit/src/widgets/conversation_header.dart';
import 'package:conversation_kit/src/widgets/conversation_plus_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('opens the Figma menu under the plus button', (tester) async {
    final semantics = tester.ensureSemantics();
    ConversationMenuAction? selected;
    await tester.pumpWidget(
      _wrap(
        ConversationHeader(
          onSearch: () {},
          onMenuAction: (action) => selected = action,
        ),
      ),
    );

    expect(find.text('Chat'), findsOneWidget);
    final anchor = tester.getRect(find.bySemanticsLabel('Show menu'));
    expect(anchor.size, const Size(40, 40));

    await tester.tap(find.bySemanticsLabel('Show menu'));
    await tester.pumpAndSettle();

    final menu = tester.getRect(find.byType(ConversationPlusMenu));
    expect(menu.width, 200);
    // Right-aligned with the button, one point above its bottom edge.
    expect(menu.right, closeTo(anchor.right, 0.01));
    expect(menu.top, closeTo(anchor.bottom - 1, 0.01));

    await tester.tap(find.text('Advanced Group'));
    await tester.pumpAndSettle();
    expect(selected, ConversationMenuAction.advancedGroup);
    expect(find.byType(ConversationPlusMenu), findsNothing);

    semantics.dispose();
  });

  testWidgets('shows the Figma search hint', (tester) async {
    await tester.pumpWidget(
      _wrap(
        ConversationHeader(onSearch: () {}, onMenuAction: (_) {}),
      ),
    );

    expect(find.text('Search Message'), findsOneWidget);
    expect(tester.getSize(find.text('Search Message')).height, lessThan(40));
  });
}

Widget _wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      ConversationKitLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: ConversationKitLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}
