// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/src/chat_theme.dart';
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

  test('default light keeps the Figma chat colors', () {
    expect(ChatTheme.primary, const Color(0xFF0078FF));
    expect(ChatTheme.background, Colors.white);
    expect(ChatTheme.labelText, const Color(0xFF333333));
    expect(ChatTheme.incomingText, const Color(0xFF111111));
    expect(ChatTheme.chipBackground, const Color(0xFFF0F2F5));
    expect(ChatTheme.mentionText, const Color(0xFF1861DF));
    expect(ChatTheme.linkText(outgoing: false), const Color(0xFF8EC5FF));
    expect(ChatTheme.linkText(outgoing: true), const Color(0xFF8EC5FF));
  });

  test('demo light uses the demo skin tokens', () {
    UIKitPalette.configure(
      skinId: 'demo',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );

    expect(ChatTheme.background, UIKitTokens.demoLight.background);
    expect(ChatTheme.primary, UIKitTokens.demoLight.brand);
    expect(ChatTheme.labelText, UIKitTokens.demoLight.incomingText);
    expect(ChatTheme.incomingText, UIKitTokens.demoLight.incomingText);
  });

  test('dark mode uses readable dark tokens for sheets and mentions', () {
    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.dark,
      platformBrightness: Brightness.light,
    );

    expect(ChatTheme.background, UIKitTokens.defaultDark.background);
    expect(ChatTheme.labelText, UIKitTokens.defaultDark.incomingText);
    expect(ChatTheme.secondaryText, UIKitTokens.defaultDark.textSecondary);
    expect(ChatTheme.sheetBackground, UIKitTokens.defaultDark.card);
    expect(ChatTheme.chipBackground, UIKitTokens.defaultDark.inputBackground);
    expect(ChatTheme.mentionText, UIKitTokens.defaultDark.brand);
    expect(ChatTheme.glassGradientStart, isNot(Colors.white));
    expect(
      ChatTheme.linkText(outgoing: true),
      UIKitTokens.defaultDark.outgoingText,
    );
    expect(ChatTheme.linkText(outgoing: false), UIKitTokens.defaultDark.brand);
  });
}
