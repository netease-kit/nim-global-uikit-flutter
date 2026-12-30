// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:conversation_kit/src/widgets/conversation_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );
  });

  test('default light keeps the Figma conversation colors', () {
    expect(ConversationTheme.pageBackground, Colors.white);
    expect(ConversationTheme.rowBackground, Colors.white);
    expect(ConversationTheme.searchBackground, const Color(0xFFF0F2F5));
    expect(ConversationTheme.searchHighlight, const Color(0xFF0078FF));
    expect(ConversationTheme.divider, const Color(0xFFEEF0F6));
  });

  test('demo light follows the demo skin tokens', () {
    UIKitPalette.configure(
      skinId: 'demo',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );

    expect(ConversationTheme.pageBackground, UIKitTokens.demoLight.background);
    expect(ConversationTheme.searchBackground,
        UIKitTokens.demoLight.inputBackground);
    expect(ConversationTheme.searchHighlight, UIKitTokens.demoLight.brand);
    expect(ConversationTheme.primaryText, UIKitTokens.demoLight.textPrimary);
  });

  test('dark mode switches page, divider and search surfaces', () {
    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.dark,
      platformBrightness: Brightness.light,
    );

    expect(
        ConversationTheme.pageBackground, UIKitTokens.defaultDark.background);
    expect(ConversationTheme.searchDivider, UIKitTokens.defaultDark.divider);
    expect(
      ConversationTheme.searchClearIcon,
      UIKitTokens.defaultDark.textSecondary,
    );
    expect(ConversationTheme.primaryText, UIKitTokens.defaultDark.textPrimary);
    expect(
      ConversationTheme.unreadForeground,
      UIKitTokens.defaultDark.outgoingText,
    );
  });
}
