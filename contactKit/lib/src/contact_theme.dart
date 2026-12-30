// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

/// Visual tokens for the contacts module.
///
/// Light values mirror the Figma contacts boards; dark values fall back to the
/// shared semantic tokens so skins and dark mode keep working.
abstract final class ContactTheme {
  static bool get _usesDefaultLight => UIKitPalette.isDefaultLight;

  static Color get pageBackground => UIKitPalette.background;

  /// Primary action blue. The default light skin mirrors the Figma
  /// `#0078FF`; other skins keep their own semantic brand token.
  static Color get brand =>
      _usesDefaultLight ? const Color(0xFF0078FF) : UIKitPalette.brand;

  /// Large navigation title, e.g. `Contacts`.
  static Color get title =>
      _usesDefaultLight ? const Color(0xFF333333) : UIKitPalette.textPrimary;

  /// Friend names and feature entry labels.
  static Color get primaryText =>
      _usesDefaultLight ? const Color(0xFF111111) : UIKitPalette.textPrimary;

  /// Section letters, index bar letters and secondary hints.
  static Color get secondaryText =>
      _usesDefaultLight ? const Color(0xFF858585) : UIKitPalette.textSecondary;

  static Color get divider =>
      _usesDefaultLight ? const Color(0xFFEEF0F6) : UIKitPalette.divider;

  static Color get searchBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Search field placeholder.
  static Color get searchHint =>
      _usesDefaultLight ? const Color(0xFF555555) : UIKitPalette.textSecondary;

  /// Placeholder and clear icon of the people search field.
  static Color get searchPlaceholder =>
      _usesDefaultLight ? const Color(0xFF999999) : UIKitPalette.textSecondary;

  /// Figma `rgba(237, 240, 246, 0.8)` fill of the group search `Request` pill.
  static Color get requestPillBackground => _usesDefaultLight
      ? const Color(0xCCEDF0F6)
      : UIKitPalette.inputBackground;

  /// Figma `#EDF0F6` fill of the `Group Owner` badge on the group profile.
  static Color get badgeBackground => _usesDefaultLight
      ? const Color(0xFFEDF0F6)
      : UIKitPalette.inputBackground;

  static Color get unread => UIKitPalette.danger;
  static Color get online => UIKitPalette.online;

  /// Foreground text/icon on a brand-colored surface.
  static Color get brandForeground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.outgoingText;

  /// Foreground text/icon on an unread badge.
  static Color get unreadForeground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.outgoingText;
  static Color get offline => UIKitPalette.textSecondary;
  static Color get entryIconBackground => UIKitPalette.surface;

  /// Section titles on the friend profile page, e.g. `Profile`.
  static Color get sectionTitle => primaryText;

  /// The signature line under the friend profile name.
  static Color get signatureText =>
      _usesDefaultLight ? const Color(0xFF333333) : UIKitPalette.textSecondary;

  /// Trailing value text inside a friend profile row.
  static Color get rowValue =>
      _usesDefaultLight ? const Color(0x99333333) : UIKitPalette.textSecondary;

  /// Chevron and secondary icons of friend profile rows.
  static Color get rowChevron =>
      _usesDefaultLight ? const Color(0xFF555555) : UIKitPalette.textSecondary;

  /// Gray content panel under the friend profile header.
  static Color get panelBackground =>
      _usesDefaultLight ? const Color(0xFFF0F2F5) : UIKitPalette.background;

  /// The light friend profile design paints a blurred hero image behind the
  /// navigation bar, avatar and signature. Dark mode stays on the flat panel.
  static bool get showProfileHeroBackground => !UIKitPalette.isDark;

  /// Top color of the profile hero gradient.
  static Color get profileGradientTop =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Fade color of the profile hero gradient.
  static Color get profileGradientFade => _usesDefaultLight
      ? const Color(0x00F0F2F5)
      : UIKitPalette.surface.withValues(alpha: 0);

  /// White grouped cards in the friend profile content panel.
  static Color get cardBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Background of a friend profile quick action tile.
  static Color get actionTileBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Caption color of a friend profile quick action tile.
  static Color get actionTileForeground =>
      _usesDefaultLight ? const Color(0xFF333333) : UIKitPalette.textPrimary;

  /// Icon color of a friend profile quick action tile.
  static Color get actionTileIcon =>
      _usesDefaultLight ? const Color(0xFF111111) : UIKitPalette.textPrimary;

  /// Value text inside the friend profile information cards.
  static Color get profileValueText =>
      _usesDefaultLight ? const Color(0xFF555555) : UIKitPalette.textSecondary;

  /// Chevron inside the friend profile "More action" card.
  static Color get profileChevron =>
      _usesDefaultLight ? const Color(0xFF999999) : UIKitPalette.textSecondary;

  /// Destructive friend profile row, e.g. `Block Emma Wilson`.
  static Color get destructiveRow =>
      _usesDefaultLight ? const Color(0xFFF24957) : UIKitPalette.danger;

  /// Capsule action background inside the friend profile confirmation sheet.
  static Color get sheetButtonBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Background of the circular glass buttons in the friend profile header.
  static Color get glassButtonBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Hairline border of the circular glass buttons.
  static Color get glassButtonBorder =>
      _usesDefaultLight ? const Color(0xFFE8E8E8) : UIKitPalette.divider;

  /// Border of an unchecked selection circle.
  static Color get checkboxBorder =>
      _usesDefaultLight ? const Color(0xFFC6CAD0) : UIKitPalette.divider;

  /// Border of a disabled selection circle.
  static Color get checkboxDisabledBorder =>
      _usesDefaultLight ? const Color(0xFFE0E3E8) : UIKitPalette.divider;

  /// Background of a disabled primary button.
  static Color get disabledBrand => _usesDefaultLight
      ? Color.lerp(brand, Colors.white, 0.55)!
      : Color.lerp(brand, UIKitPalette.background, 0.55)!;

  /// Figma avatar palette for contacts without a profile picture.
  static const avatarPalette = <Color>[
    Color(0xFF60CFA7),
    Color(0xFF854FE2),
    Color(0xFF537FF4),
    Color(0xFF53C3F3),
    Color(0xFFBE65D9),
    Color(0xFFE9749D),
  ];

  static Color avatarColorFor(String value) {
    return avatarPalette[value.hashCode.abs() % avatarPalette.length];
  }
}
