// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:conversation_kit/l10n/generated/conversation_kit_localizations.dart';
import 'package:conversation_kit/src/widgets/conversation_search_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses the localized friends and group section titles', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const Locale('en')));
    await _search(tester);

    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Discussion Group'), findsOneWidget);
    expect(find.text('Advanced Group'), findsOneWidget);
  });

  testWidgets('matches the domestic 好友 / 讨论组 / 高级群 titles', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(const Locale('zh')));
    await _search(tester);

    expect(find.text('好友'), findsOneWidget);
    expect(find.text('讨论组'), findsOneWidget);
    expect(find.text('高级群'), findsOneWidget);
  });
}

Future<void> _search(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField), 'a');
  await tester.pump(const Duration(milliseconds: 320));
  await tester.pumpAndSettle();
}

Widget _wrap(Locale locale) {
  return ProviderScope(
    overrides: [
      searchRepositoryProvider.overrideWithValue(const _FakeSearchRepository()),
    ],
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        ConversationKitLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: ConversationKitLocalizations.supportedLocales,
      home: const ConversationSearchPage(),
    ),
  );
}

class _FakeSearchRepository implements SearchRepository {
  const _FakeSearchRepository();

  @override
  Future<List<FriendSearchResult>> searchFriends(String keyword) async {
    return const [FriendSearchResult(accountId: 'alice', title: 'Alice')];
  }

  @override
  Future<List<TeamSearchResult>> searchTeams(String keyword) async {
    return const [
      TeamSearchResult(teamId: 'team-1', title: 'Design Talk', advanced: false),
      TeamSearchResult(teamId: 'team-2', title: 'Product Lab', advanced: true),
    ];
  }
}
