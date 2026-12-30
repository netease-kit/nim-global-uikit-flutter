// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:conversation_kit/l10n/generated/conversation_kit_localizations.dart';
import 'package:conversation_kit/src/widgets/conversation_plus_menu.dart';
import 'package:conversation_kit/src/widgets/conversation_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the four Figma entries and returns the selection', (
    tester,
  ) async {
    ConversationMenuAction? selected;
    await tester.pumpWidget(
      _wrap(
        ConversationPlusMenu(onSelected: (action) => selected = action),
      ),
    );

    expect(find.text('Add Friend'), findsOneWidget);
    expect(find.text('Join Group'), findsOneWidget);
    expect(find.text('Discussion Group'), findsOneWidget);
    expect(find.text('Advanced Group'), findsOneWidget);
    expect(
      tester.getSize(find.byType(ConversationPlusMenu)).width,
      ConversationTheme.menuWidth,
    );

    await tester.tap(find.text('Discussion Group'));
    expect(selected, ConversationMenuAction.discussionGroup);
  });

  testWidgets('localizes discussion and advanced groups like the domestic UI', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ConversationPlusMenu(onSelected: (_) {}),
        locale: const Locale('zh'),
      ),
    );

    expect(find.text('添加好友'), findsOneWidget);
    expect(find.text('加入群组'), findsOneWidget);
    expect(find.text('讨论组'), findsOneWidget);
    expect(find.text('高级群'), findsOneWidget);
  });
}

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      ConversationKitLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: ConversationKitLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SingleChildScrollView(child: child),
      ),
    ),
  );
}
