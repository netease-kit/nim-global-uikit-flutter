// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

/// Semantic colors shared by the demo and UI Kit modules.
class UIKitTheme extends ThemeExtension<UIKitTheme> {
  const UIKitTheme({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textSecondary,
    required this.divider,
    required this.inputBackground,
    required this.brand,
    required this.danger,
    required this.online,
    required this.incomingBubble,
    required this.outgoingBubble,
    required this.incomingText,
    required this.outgoingText,
    required this.pinnedBackground,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textSecondary;
  final Color divider;
  final Color inputBackground;
  final Color brand;
  final Color danger;
  final Color online;
  final Color incomingBubble;
  final Color outgoingBubble;
  final Color incomingText;
  final Color outgoingText;
  final Color pinnedBackground;

  factory UIKitTheme.fromTokens(UIKitTokens tokens) {
    return UIKitTheme(
      background: tokens.background,
      surface: tokens.surface,
      card: tokens.card,
      textPrimary: tokens.textPrimary,
      textSecondary: tokens.textSecondary,
      divider: tokens.divider,
      inputBackground: tokens.inputBackground,
      brand: tokens.brand,
      danger: tokens.danger,
      online: tokens.online,
      incomingBubble: tokens.incomingBubble,
      outgoingBubble: tokens.outgoingBubble,
      incomingText: tokens.incomingText,
      outgoingText: tokens.outgoingText,
      pinnedBackground: tokens.pinnedBackground,
    );
  }

  static UIKitTheme of(BuildContext context) {
    return Theme.of(context).extension<UIKitTheme>() ?? light;
  }

  static const light = UIKitTheme(
    background: Colors.white,
    surface: Color(0xFFF7F8FA),
    card: Colors.white,
    textPrimary: Color(0xFF1F2329),
    textSecondary: Color(0xFF8A9099),
    divider: Color(0xFFEDEFF2),
    inputBackground: Color(0xFFF2F3F5),
    brand: Color(0xFF0A84FF),
    danger: Color(0xFFE5484D),
    online: Color(0xFF34C759),
    incomingBubble: Color(0xFFF2F3F5),
    outgoingBubble: Color(0xFF0A84FF),
    incomingText: Color(0xFF1F2329),
    outgoingText: Colors.white,
    pinnedBackground: Color(0xFFF7F9FC),
  );

  static const dark = UIKitTheme(
    background: Color(0xFF111214),
    surface: Color(0xFF1A1C1F),
    card: Color(0xFF1F2226),
    textPrimary: Color(0xFFF2F3F5),
    textSecondary: Color(0xFF9AA0A8),
    divider: Color(0xFF2C3036),
    inputBackground: Color(0xFF25292E),
    brand: Color(0xFF4C9AFF),
    danger: Color(0xFFFF6369),
    online: Color(0xFF3DDC84),
    incomingBubble: Color(0xFF25292E),
    outgoingBubble: Color(0xFF4C9AFF),
    incomingText: Color(0xFFF2F3F5),
    outgoingText: Colors.white,
    pinnedBackground: Color(0xFF1F2226),
  );

  @override
  UIKitTheme copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? textPrimary,
    Color? textSecondary,
    Color? divider,
    Color? inputBackground,
    Color? brand,
    Color? danger,
    Color? online,
    Color? incomingBubble,
    Color? outgoingBubble,
    Color? incomingText,
    Color? outgoingText,
    Color? pinnedBackground,
  }) {
    return UIKitTheme(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      divider: divider ?? this.divider,
      inputBackground: inputBackground ?? this.inputBackground,
      brand: brand ?? this.brand,
      danger: danger ?? this.danger,
      online: online ?? this.online,
      incomingBubble: incomingBubble ?? this.incomingBubble,
      outgoingBubble: outgoingBubble ?? this.outgoingBubble,
      incomingText: incomingText ?? this.incomingText,
      outgoingText: outgoingText ?? this.outgoingText,
      pinnedBackground: pinnedBackground ?? this.pinnedBackground,
    );
  }

  @override
  UIKitTheme lerp(UIKitTheme? other, double t) {
    if (other == null) {
      return this;
    }
    return UIKitTheme(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      inputBackground: Color.lerp(inputBackground, other.inputBackground, t)!,
      brand: Color.lerp(brand, other.brand, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      online: Color.lerp(online, other.online, t)!,
      incomingBubble: Color.lerp(incomingBubble, other.incomingBubble, t)!,
      outgoingBubble: Color.lerp(outgoingBubble, other.outgoingBubble, t)!,
      incomingText: Color.lerp(incomingText, other.incomingText, t)!,
      outgoingText: Color.lerp(outgoingText, other.outgoingText, t)!,
      pinnedBackground: Color.lerp(
        pinnedBackground,
        other.pinnedBackground,
        t,
      )!,
    );
  }
}
