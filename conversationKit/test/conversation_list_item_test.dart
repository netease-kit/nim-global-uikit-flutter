// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:conversation_kit/l10n/generated/conversation_kit_localizations.dart';
import 'package:conversation_kit/src/widgets/conversation_list_item.dart';
import 'package:conversation_kit/src/widgets/conversation_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders title, preview, mention and 99+ unread count', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ConversationListItem(
          conversation: _conversation(
            unreadCount: 135,
            mentioned: true,
            pinned: true,
          ),
          onTap: () {},
          onLongPress: () {},
        ),
      ),
    );

    expect(find.text('Alice'), findsOneWidget);
    // Figma `23808-12405`: "Mentioned you" (semibold blue) directly followed by
    // the message preview on the same line.
    expect(find.text('Mentioned you\u00b7hello'), findsOneWidget);
    final preview = tester.widget<Text>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.textSpan?.toPlainText() == 'Mentioned you\u00b7hello',
      ),
    );
    final mentionSpan = (preview.textSpan! as TextSpan).children!.first;
    expect((mentionSpan as TextSpan).style?.color, ConversationTheme.mention);
    expect(mentionSpan.style?.fontWeight, FontWeight.w600);
    expect(find.text('99+'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Material &&
            widget.color == ConversationTheme.pinnedBackground,
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders the mute icon and unread dot for muted conversations', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        ConversationListItem(
          conversation: _conversation(unreadCount: 3, muted: true),
          onTap: () {},
          onLongPress: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.notifications_off_outlined), findsOneWidget);
    expect(find.text('3'), findsNothing);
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

ConversationSummary _conversation({
  int unreadCount = 0,
  bool muted = false,
  bool mentioned = false,
  bool pinned = false,
}) {
  return ConversationSummary(
    conversationId: 'me|1|peer',
    kind: ConversationKind.p2p,
    targetId: 'peer',
    title: 'Alice',
    avatarUrl: null,
    preview: const ConversationMessagePreview(
      kind: MessagePreviewKind.text,
      text: 'hello',
    ),
    lastMessageAt: DateTime(2026, 12, 4, 10, 30),
    unreadCount: unreadCount,
    muted: muted,
    pinned: pinned,
    mentioned: mentioned,
    online: true,
  );
}
