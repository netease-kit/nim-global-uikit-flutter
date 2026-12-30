// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:conversation_kit/l10n/generated/conversation_kit_localizations.dart';
import 'package:conversation_kit/src/widgets/conversation_list_item.dart';
import 'package:conversation_kit/src/widgets/conversation_swipe_row.dart';
import 'package:conversation_kit/src/widgets/conversation_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('reveals the Figma card and actions on a left swipe', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var muteCalls = 0;
    var pinCalls = 0;
    var deleteCalls = 0;
    var rowTaps = 0;
    Color? cardColor;
    double? dividerOpacity;

    await tester.pumpWidget(
      _wrap(
        ConversationSwipeRow(
          muted: false,
          pinned: false,
          onMute: () => muteCalls++,
          onPin: () => pinCalls++,
          onDelete: () => deleteCalls++,
          rowBuilder: (context, backgroundColor, divider) {
            cardColor = backgroundColor;
            dividerOpacity = divider;
            return ConversationListItem(
              conversation: _conversation(),
              backgroundColor: backgroundColor,
              dividerOpacity: divider,
              onTap: () => rowTaps++,
              onLongPress: () {},
            );
          },
        ),
      ),
    );

    // Closed: plain white row with the inset divider.
    expect(cardColor, Colors.white);
    expect(dividerOpacity, 1);

    await tester.drag(
      find.byType(ConversationSwipeRow),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();

    // Open: grey 20pt card without the divider, plus the three actions.
    expect(cardColor, ConversationTheme.swipeBackground);
    expect(dividerOpacity, 0);
    expect(find.bySemanticsLabel('Mute'), findsOneWidget);
    expect(find.bySemanticsLabel('Pin'), findsOneWidget);
    expect(find.bySemanticsLabel('Delete'), findsOneWidget);
    expect(_hasSvgAsset(tester, 'conv_mute.svg'), isTrue);
    expect(_hasSvgAsset(tester, 'conv_pin.svg'), isTrue);
    expect(_actionColor(tester, 'Mute'), ConversationTheme.swipeMute);
    expect(_actionColor(tester, 'Pin'), ConversationTheme.swipePin);

    await tester.tap(find.bySemanticsLabel('Mute'));
    await tester.pumpAndSettle();
    expect(muteCalls, 1);
    expect(cardColor, Colors.white);

    await tester.drag(
      find.byType(ConversationSwipeRow),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Pin'));
    await tester.pumpAndSettle();
    expect(pinCalls, 1);
    expect(cardColor, Colors.white);

    await tester.drag(
      find.byType(ConversationSwipeRow),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Delete'));
    await tester.pumpAndSettle();
    expect(deleteCalls, 1);

    // A tap while open closes the row instead of entering the chat.
    await tester.drag(
      find.byType(ConversationSwipeRow),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();
    expect(cardColor, ConversationTheme.swipeBackground);
    await tester.tapAt(tester.getCenter(find.byType(ConversationListItem)));
    await tester.pumpAndSettle();
    expect(rowTaps, 0);
    expect(cardColor, Colors.white);

    semantics.dispose();
  });

  testWidgets('keeps the pinned background while the row is closed', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Color? cardColor;
    await tester.pumpWidget(
      _wrap(
        ConversationSwipeRow(
          muted: false,
          pinned: true,
          onMute: () {},
          onPin: () {},
          onDelete: () {},
          rowBuilder: (context, backgroundColor, divider) {
            cardColor = backgroundColor;
            return ConversationListItem(
              conversation: _conversation(pinned: true),
              backgroundColor: backgroundColor,
              dividerOpacity: divider,
              onTap: () {},
              onLongPress: () {},
            );
          },
        ),
      ),
    );

    expect(cardColor, ConversationTheme.pinnedBackground);
    semantics.dispose();
  });

  testWidgets('uses Unmute when the conversation is already muted', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        ConversationSwipeRow(
          muted: true,
          pinned: false,
          onMute: () {},
          onPin: () {},
          onDelete: () {},
          rowBuilder: (context, backgroundColor, divider) =>
              ConversationListItem(
            conversation: _conversation(muted: true),
            backgroundColor: backgroundColor,
            dividerOpacity: divider,
            onTap: () {},
            onLongPress: () {},
          ),
        ),
      ),
    );
    await tester.drag(
      find.byType(ConversationSwipeRow),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Unmute'), findsOneWidget);
    expect(_hasSvgAsset(tester, 'conv_unmute.svg'), isTrue);
    expect(_actionColor(tester, 'Unmute'), ConversationTheme.swipeUnmute);
    semantics.dispose();
  });

  testWidgets('uses the Figma cancel icons when muted and pinned', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _wrap(
        ConversationSwipeRow(
          muted: true,
          pinned: true,
          onMute: () {},
          onPin: () {},
          onDelete: () {},
          rowBuilder: (context, backgroundColor, divider) =>
              ConversationListItem(
            conversation: _conversation(muted: true, pinned: true),
            backgroundColor: backgroundColor,
            dividerOpacity: divider,
            onTap: () {},
            onLongPress: () {},
          ),
        ),
      ),
    );
    await tester.drag(
      find.byType(ConversationSwipeRow),
      const Offset(-180, 0),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Unmute'), findsOneWidget);
    expect(find.bySemanticsLabel('Unpin'), findsOneWidget);
    expect(_hasSvgAsset(tester, 'conv_unmute.svg'), isTrue);
    expect(_hasSvgAsset(tester, 'conv_unpin.svg'), isTrue);
    expect(_actionColor(tester, 'Unmute'), ConversationTheme.swipeUnmute);
    expect(_actionColor(tester, 'Unpin'), ConversationTheme.swipeUnpin);
    semantics.dispose();
  });
}

Color? _actionColor(WidgetTester tester, String label) {
  final material = tester.widget<Material>(
    find
        .descendant(
          of: find.bySemanticsLabel(label),
          matching: find.byType(Material),
        )
        .first,
  );
  return material.color;
}

bool _hasSvgAsset(WidgetTester tester, String assetName) {
  return tester.widgetList<SvgPicture>(find.byType(SvgPicture)).any((picture) {
    final loader = picture.bytesLoader;
    return loader is SvgAssetLoader && loader.assetName.contains(assetName);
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
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 402, child: child),
      ),
    ),
  );
}

ConversationSummary _conversation({bool muted = false, bool pinned = false}) {
  return ConversationSummary(
    conversationId: 'me|1|peer',
    kind: ConversationKind.p2p,
    targetId: 'peer',
    title: 'Ethan Carter',
    avatarUrl: null,
    preview: const ConversationMessagePreview(
      kind: MessagePreviewKind.text,
      text: "I'll pull in the frontend teammate",
    ),
    lastMessageAt: DateTime(2026, 10, 12, 21),
    unreadCount: 0,
    muted: muted,
    pinned: pinned,
    mentioned: false,
    online: true,
  );
}
