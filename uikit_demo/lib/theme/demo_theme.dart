// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import 'uikit_theme.dart';

/// Theme builder for the demo shell.
abstract final class DemoTheme {
  /// Whether [tokens] belong to the built-in default skin.
  ///
  /// The default skin keeps the original Material-derived palette so its
  /// appearance does not change; every other skin drives the Material scheme
  /// from its semantic tokens.
  static bool _isDefaultSkin(UIKitTokens tokens) {
    return tokens == UIKitTokens.defaultLight ||
        tokens == UIKitTokens.defaultDark;
  }

  static ColorScheme _schemeFor(
    UIKitTokens tokens,
    Brightness brightness,
  ) {
    final base = ColorScheme.fromSeed(
      seedColor: tokens.brand,
      brightness: brightness,
    );
    if (_isDefaultSkin(tokens)) {
      return base;
    }
    final onPrimary = tokens.outgoingText;
    return base.copyWith(
      primary: tokens.brand,
      onPrimary: onPrimary,
      secondary: tokens.brand,
      onSecondary: onPrimary,
      surface: tokens.card,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textSecondary,
      outline: tokens.divider,
      outlineVariant: tokens.divider,
      error: tokens.danger,
      surfaceContainerLowest: tokens.background,
      surfaceContainerLow: tokens.background,
      surfaceContainer: tokens.surface,
      surfaceContainerHigh: tokens.card,
      surfaceContainerHighest: tokens.card,
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData light({UIKitTokens tokens = UIKitTokens.defaultLight}) {
    final scheme = _schemeFor(tokens, Brightness.light);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      cardColor: _isDefaultSkin(tokens) ? null : tokens.card,
      extensions: [UIKitTheme.fromTokens(tokens)],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        systemOverlayStyle: UIKitSystemUi.forBrightness(Brightness.light),
      ),
      dividerColor: tokens.divider,
    );
  }

  static ThemeData dark({UIKitTokens tokens = UIKitTokens.defaultDark}) {
    final scheme = _schemeFor(tokens, Brightness.dark);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.background,
      cardColor: _isDefaultSkin(tokens) ? null : tokens.card,
      extensions: [UIKitTheme.fromTokens(tokens)],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.background,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        systemOverlayStyle: UIKitSystemUi.forBrightness(Brightness.dark),
      ),
      dividerColor: tokens.divider,
    );
  }
}
