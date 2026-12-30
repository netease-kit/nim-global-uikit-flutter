// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

/// Visual tokens used by the conversation list.
abstract final class ConversationTheme {
  // Values mirror the overseas conversation frame in Figma. Non-default skins
  // keep their semantic tokens so the list follows the host theme.
  static bool get _usesDefaultLight => UIKitPalette.isDefaultLight;

  /// Page background of the conversation list and its search page.
  static Color get pageBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.background;

  /// Background of a regular conversation row.
  static Color get rowBackground => pageBackground;

  /// Background of a floating navigation button on the search page.
  static Color get floatingButtonBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Background of a pinned conversation row.
  static Color get pinnedBackground => UIKitPalette.pinnedBackground;

  /// Divider color between conversation rows. Figma: `#EEF0F6`.
  static Color get divider =>
      _usesDefaultLight ? const Color(0xFFEEF0F6) : UIKitPalette.divider;

  /// Primary text color. Figma: `#111111`.
  static Color get primaryText =>
      _usesDefaultLight ? const Color(0xFF111111) : UIKitPalette.textPrimary;

  /// Secondary text color. Figma: `#999999`.
  static Color get secondaryText =>
      _usesDefaultLight ? const Color(0xFF999999) : UIKitPalette.textSecondary;

  /// Unread badge color. Figma: `#F24957`.
  static Color get unread =>
      _usesDefaultLight ? const Color(0xFFF24957) : UIKitPalette.danger;

  /// Text color on an unread badge.
  static Color get unreadForeground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.outgoingText;

  /// "Mentioned you" label color. Figma `23808-12405`: `#0078FF`.
  static Color get mention =>
      _usesDefaultLight ? const Color(0xFF0078FF) : UIKitPalette.brand;

  /// Online status color.
  static Color get online => UIKitPalette.online;

  /// Offline status color.
  static Color get offline => UIKitPalette.textSecondary;

  /// Search field background. Figma: `#F0F2F5`.
  static Color get searchBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Search hint color.
  static Color get searchHint => secondaryText;

  /// Search result row divider. Figma: `#EDEDED`.
  static Color get searchDivider =>
      _usesDefaultLight ? const Color(0xFFEDEDED) : UIKitPalette.divider;

  /// Clear icon shown inside the search field. Figma: `#9A9A9F`.
  static Color get searchClearIcon =>
      _usesDefaultLight ? const Color(0xFF9A9A9F) : UIKitPalette.textSecondary;

  /// Highlight color for the matched search text. Figma: `#0078FF`.
  static Color get searchHighlight =>
      _usesDefaultLight ? const Color(0xFF0078FF) : UIKitPalette.brand;

  /// Page title color. Figma: `#333333`.
  static Color get headerTitle =>
      _usesDefaultLight ? const Color(0xFF333333) : UIKitPalette.textPrimary;

  /// Header action icon color. Figma: `#111111`.
  static Color get headerIcon =>
      _usesDefaultLight ? const Color(0xFF111111) : UIKitPalette.textPrimary;

  /// Search field icon color. Figma: `#555555`.
  static Color get searchIcon =>
      _usesDefaultLight ? const Color(0xFF555555) : UIKitPalette.textSecondary;

  /// Background of the row while it is swiped open. Figma: `#F0F2F5`.
  static Color get swipeBackground => searchBackground;

  /// Mute action circle. Figma: `#555555`.
  static const Color swipeMute = Color(0xFF555555);

  /// Unmute action circle shown when the conversation is muted.
  /// Figma `24349-23609`: `#333333`.
  static const Color swipeUnmute = Color(0xFF333333);

  /// Pin action circle. Figma: `#0078FF`.
  static const Color swipePin = Color(0xFF0078FF);

  /// Unpin action circle shown when the conversation is pinned.
  /// Figma `24349-23607`: `#1861DF`.
  static const Color swipeUnpin = Color(0xFF1861DF);

  /// Delete action circle. Figma: `#F24957`.
  static const Color swipeDelete = Color(0xFFF24957);

  /// Background of a confirmation sheet action button. Figma: `#F0F2F5`.
  static Color get sheetButtonBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Popup menu surface.
  static Color get menuBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Popup menu label and icon color. Figma: `#111111`.
  static Color get menuContent => primaryText;

  /// Avatar color palette.
  static const avatarPalette = <Color>[
    Color(0xFF8EC9AE),
    Color(0xFF6F91DE),
    Color(0xFF9A75C9),
    Color(0xFFDFAA65),
    Color(0xFF5FB4C8),
  ];

  /// Returns a stable avatar color for [value].
  static Color avatarColorFor(String value) {
    final index = value.hashCode.abs() % avatarPalette.length;
    return avatarPalette[index];
  }

  /// Height of the branded title bar. Figma: 60.
  static const headerHeight = 60.0;

  /// Horizontal inset of the conversation rows. Figma: 8.
  static const listHorizontalInset = 8.0;

  /// Fixed height of a conversation row. Figma: 64.
  static const rowHeight = 64.0;

  /// Horizontal padding inside a conversation row. Figma: 12.
  static const rowHorizontalPadding = 12.0;

  /// Conversation avatar diameter. Figma: 40.
  static const rowAvatarSize = 40.0;

  /// Gap between the avatar and the text column. Figma: 12.
  static const rowAvatarGap = 12.0;

  /// Diameter of a swipe action button. Figma: 40.
  static const swipeActionSize = 40.0;

  /// Gap between the swipe card and the actions, and between actions.
  static const swipeActionGap = 10.0;

  /// Corner radius of the swipe card. Figma: 20.
  static const swipeCardRadius = 20.0;

  /// Width of the top-right popup menu. Figma: 200.
  static const menuWidth = 200.0;

  /// Corner radius of the top-right popup menu. Figma: 20.
  static const menuRadius = 20.0;

  /// Corner radius of one popup menu entry. Figma: 12.
  static const menuItemRadius = 12.0;
}
