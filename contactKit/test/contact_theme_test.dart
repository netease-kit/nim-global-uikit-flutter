// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/src/contact_theme.dart';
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

  test('default light keeps the Figma contact colors', () {
    expect(ContactTheme.pageBackground, Colors.white);
    expect(ContactTheme.title, const Color(0xFF333333));
    expect(ContactTheme.primaryText, const Color(0xFF111111));
    expect(ContactTheme.searchBackground, const Color(0xFFF0F2F5));
    expect(ContactTheme.panelBackground, const Color(0xFFF0F2F5));
    expect(ContactTheme.cardBackground, Colors.white);
    expect(ContactTheme.brand, const Color(0xFF0078FF));
  });

  test('demo light follows the demo skin tokens', () {
    UIKitPalette.configure(
      skinId: 'demo',
      themeMode: ThemeMode.light,
      platformBrightness: Brightness.light,
    );

    expect(ContactTheme.pageBackground, UIKitTokens.demoLight.background);
    expect(ContactTheme.title, UIKitTokens.demoLight.textPrimary);
    expect(ContactTheme.primaryText, UIKitTokens.demoLight.textPrimary);
    expect(
        ContactTheme.searchBackground, UIKitTokens.demoLight.inputBackground);
    expect(ContactTheme.panelBackground, UIKitTokens.demoLight.background);
    expect(ContactTheme.brand, UIKitTokens.demoLight.brand);
    expect(ContactTheme.brandForeground, Colors.white);
  });

  test('dark mode switches cards, panels and checkboxes', () {
    UIKitPalette.configure(
      skinId: 'default',
      themeMode: ThemeMode.dark,
      platformBrightness: Brightness.light,
    );

    expect(ContactTheme.pageBackground, UIKitTokens.defaultDark.background);
    expect(ContactTheme.cardBackground, UIKitTokens.defaultDark.card);
    expect(ContactTheme.panelBackground, UIKitTokens.defaultDark.background);
    expect(ContactTheme.primaryText, UIKitTokens.defaultDark.textPrimary);
    expect(ContactTheme.checkboxBorder, UIKitTokens.defaultDark.divider);
    expect(ContactTheme.cardBackground, isNot(Colors.white));
    expect(
      ContactTheme.brandForeground,
      UIKitTokens.defaultDark.outgoingText,
    );
    expect(
      ContactTheme.unreadForeground,
      UIKitTokens.defaultDark.outgoingText,
    );
  });

  test('demo dark uses dark text on its light brand color', () {
    UIKitPalette.configure(
      skinId: 'demo',
      themeMode: ThemeMode.dark,
      platformBrightness: Brightness.light,
    );

    expect(ContactTheme.brand, UIKitTokens.demoDark.brand);
    expect(ContactTheme.brandForeground, UIKitTokens.demoDark.outgoingText);
    expect(ContactTheme.unreadForeground, UIKitTokens.demoDark.outgoingText);
  });
}
