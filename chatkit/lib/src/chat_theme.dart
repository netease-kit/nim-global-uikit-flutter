// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

/// Visual tokens for the chat UI.
abstract final class ChatTheme {
  // These values mirror the overseas conversation frame in Figma. Keeping
  // them in one place lets the message flow and composer share the same
  // visual language while leaving non-default skins on their own tokens.
  static bool get _usesDefaultLight => UIKitPalette.isDefaultLight;

  static Color get primary =>
      _usesDefaultLight ? const Color(0xFF0078FF) : UIKitPalette.brand;
  static Color get incomingBubble =>
      _usesDefaultLight ? const Color(0xFFF0F2F5) : UIKitPalette.incomingBubble;
  static Color get outgoingBubble => primary;
  static Color get incomingText =>
      _usesDefaultLight ? const Color(0xFF111111) : UIKitPalette.incomingText;
  static Color get outgoingText => UIKitPalette.outgoingText;
  static Color get secondaryText =>
      _usesDefaultLight ? const Color(0xFF999999) : UIKitPalette.textSecondary;
  static Color get divider =>
      _usesDefaultLight ? const Color(0xFFEDEFF2) : UIKitPalette.divider;
  static Color get background =>
      _usesDefaultLight ? Colors.white : UIKitPalette.background;
  static Color get inputBackground => _usesDefaultLight
      ? const Color(0xFFEDF0F6)
      : UIKitPalette.inputBackground;
  static Color get danger => UIKitPalette.danger;
  static Color get online => UIKitPalette.online;

  /// Group read receipt mark: Figma `23448-6537` uses #269244 for both the
  /// full-read check and the partial-read ring.
  static const Color receiptRead = Color(0xFF269244);

  /// Single-chat read check. PRD v4#34 keeps the domestic green #22813A.
  static const Color p2pReceiptRead = Color(0xFF22813A);

  /// Unread receipt mark. Domestic `ic_unread.svg` uses #C1C8D1.
  static const Color receiptUnread = Color(0xFFC1C8D1);

  /// @-mention text. Figma `23808-9587` / `23808-11706` use #1861DF.
  static Color get mentionText =>
      _usesDefaultLight ? const Color(0xFF1861DF) : UIKitPalette.brand;

  /// @-mention chip inside an outgoing bubble; Figma `23808-11278`.
  static Color get mentionChipOutgoing => _usesDefaultLight
      ? const Color(0xFF1861DF)
      : Color.lerp(UIKitPalette.brand, Colors.black, 0.18)!;

  /// @-mention chip inside an incoming bubble; Figma `23808-11706`.
  static Color get mentionChipIncoming => _usesDefaultLight
      ? const Color(0xFFD6E5F6)
      : UIKitPalette.inputBackground;

  /// Text color for the incoming @-mention chip.
  static Color get mentionChipIncomingText =>
      _usesDefaultLight ? const Color(0xFF1861DF) : UIKitPalette.brand;

  /// Light disc behind the partial-read ring; Figma uses #EDF0F6 at 80%.
  static const Color receiptRingBackground = Color(0xCCEDF0F6);

  /// Group header subtitle ("12 members"); Figma uses #555555.
  static Color get headerSubtitle =>
      _usesDefaultLight ? const Color(0xFF555555) : UIKitPalette.textSecondary;

  /// Card-style bubbles (file, merged forward) use the domestic white card.
  static Color get cardBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  static Color get cardBorder =>
      _usesDefaultLight ? const Color(0xFFDBE0E8) : UIKitPalette.divider;

  /// Composer pill fill. Figma uses `rgba(237, 240, 246, 0.8)`; the alpha is
  /// what lets the message list show through the pill's own backdrop blur.
  static Color get composerFill => inputBackground.withValues(alpha: .8);

  /// Settings-style page background; Figma uses #EFF1F4.
  static Color get pageBackground =>
      _usesDefaultLight ? const Color(0xFFEFF1F4) : UIKitPalette.background;

  /// Card label colour on the settings page; Figma uses #333333.
  static Color get labelText =>
      _usesDefaultLight ? const Color(0xFF333333) : UIKitPalette.incomingText;

  /// Group settings page canvas; Figma `23617-8416` uses #F0F2F5.
  static Color get groupPageBackground =>
      _usesDefaultLight ? const Color(0xFFF0F2F5) : UIKitPalette.background;

  /// Message search field fill; Figma `24297-14000` uses #F0F2F5.
  static Color get searchFieldBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Pinned-message card fill; Figma `23904-19799` uses #F0F2F5.
  static Color get pinnedCardBackground =>
      _usesDefaultLight ? const Color(0xFFF0F2F5) : UIKitPalette.card;

  /// Divider inside the group settings cards; Figma uses #EEF0F6.
  static Color get groupDivider =>
      _usesDefaultLight ? const Color(0xFFEEF0F6) : UIKitPalette.divider;

  /// Secondary value text in group settings rows; Figma uses
  /// `rgba(51, 51, 51, 0.6)`.
  static Color get groupValueText =>
      _usesDefaultLight ? const Color(0x99333333) : UIKitPalette.textSecondary;

  /// Off-state track for the compact group settings switch; Figma uses a 3%
  /// black fill with a #EEEEEE hairline.
  static Color get groupSwitchTrackOff =>
      _usesDefaultLight ? const Color(0x08000000) : UIKitPalette.divider;

  /// Hairline around the off-state compact switch.
  static Color get groupSwitchBorder =>
      _usesDefaultLight ? const Color(0xFFEEEEEE) : UIKitPalette.divider;

  /// Off-state track for the settings switches; Figma uses #DBDDE4.
  static Color get switchTrackOff =>
      _usesDefaultLight ? const Color(0xFFDBDDE4) : UIKitPalette.divider;

  /// Sheet behind the emoji grid; Figma uses #F0F2F5.
  static Color get emojiPanelBackground =>
      _usesDefaultLight ? const Color(0xFFF0F2F5) : UIKitPalette.incomingBubble;

  /// Background of a reaction chip.
  static Color get chipBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Hairline around the add-reaction chip.
  static Color get chipBorder =>
      _usesDefaultLight ? Colors.white : UIKitPalette.divider;

  /// Background of a floating sheet such as the reaction palette or the
  /// mention picker.
  static Color get sheetBackground =>
      _usesDefaultLight ? Colors.white : UIKitPalette.card;

  /// Wash behind the blurred message-action layer.
  static Color get overlayWash => _usesDefaultLight
      ? Colors.white.withValues(alpha: .6)
      : UIKitPalette.background.withValues(alpha: .6);

  /// Top fill of the glass navigation buttons.
  static Color get glassGradientStart => UIKitPalette.isDark
      ? UIKitPalette.card.withValues(alpha: .82)
      : Colors.white.withValues(alpha: .62);

  /// Bottom fill of the glass navigation buttons.
  static Color get glassGradientEnd => UIKitPalette.isDark
      ? UIKitPalette.surface.withValues(alpha: .55)
      : Colors.white.withValues(alpha: .30);

  /// Hairline around the glass navigation buttons.
  static Color get glassBorder => UIKitPalette.isDark
      ? UIKitPalette.divider
      : Colors.white.withValues(alpha: .65);

  /// Placeholder behind a media thumbnail (non-video).
  static Color get thumbnailPlaceholder => _usesDefaultLight
      ? const Color(0xFFEDEFF3)
      : UIKitPalette.inputBackground;

  /// Text color of links inside a message bubble.
  static Color linkText({required bool outgoing}) {
    if (_usesDefaultLight) {
      return const Color(0xFF8EC5FF);
    }
    return outgoing ? UIKitPalette.outgoingText : UIKitPalette.brand;
  }

  /// Disabled color of the invite button icon/border.
  static Color get inviteDisabled =>
      _usesDefaultLight ? const Color(0xFFC8CCD4) : UIKitPalette.textSecondary;

  /// Disabled color of the dashed invite circle.
  static Color get inviteBorderDisabled =>
      _usesDefaultLight ? const Color(0xFFE4E7EC) : UIKitPalette.divider;

  /// Enabled icon color of the dashed invite circle.
  static Color get inviteIcon =>
      _usesDefaultLight ? const Color(0xFF999999) : UIKitPalette.textSecondary;

  /// Clear icon inside an edit field.
  static Color get clearIcon =>
      _usesDefaultLight ? const Color(0xFFC8CCD4) : UIKitPalette.textSecondary;

  static const bubbleRadius = 20.0;
  static const avatarSize = 24.0;
  static const horizontalPadding = 8.0;

  // Glass surfaces. Figma stores `BACKGROUND_BLUR.radius`; Flutter's
  // `ImageFilter.blur` takes a sigma, which is half of that radius.
  /// Top navigation bar and bottom composer bar: Figma radius 4.
  static const barBlurSigma = 2.0;

  /// Composer pill: Figma radius 10.
  static const composerBlurSigma = 5.0;

  /// Navigation bar content height (Figma header is 60 tall).
  static const headerHeight = 60.0;

  /// Composer pill height in the resting state.
  static const composerHeight = 40.0;

  /// Gap between the composer pill and the home-indicator safe area.
  static const composerBottomGap = 6.0;

  /// Reply preview above the composer (Figma `23407-10649`).
  static const replyBarHeight = 40.0;
  static const replyBarGap = 8.0;

  /// Hairline above the reply preview; Figma uses #EEF0F6.
  static Color get replyBarBorder =>
      _usesDefaultLight ? const Color(0xFFEEF0F6) : UIKitPalette.divider;

  /// Multi-select bottom bar; Figma `23980-20503` uses #F0F2F5.
  static Color get selectionBarBackground => _usesDefaultLight
      ? const Color(0xFFF0F2F5)
      : UIKitPalette.inputBackground;

  /// Figma multi-select toolbar: 8pt top padding, a 40pt action row and 40pt
  /// bottom padding that already includes the home-indicator area.
  static const selectionBarTopPadding = 8.0;
  static const selectionBarContentHeight = 40.0;
  static const selectionBarBottomPadding = 40.0;

  static double selectionBarHeight(double safeBottom) {
    final bottom = safeBottom > selectionBarBottomPadding
        ? safeBottom
        : selectionBarBottomPadding;
    return selectionBarTopPadding + selectionBarContentHeight + bottom;
  }
}
