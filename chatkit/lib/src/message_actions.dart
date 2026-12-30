// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui;

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'chat_theme.dart';
import 'reaction_emoji.dart';

/// Quick reactions shown above a long-pressed message: the reaction library's
/// shortcut row (👌 🙏 💯 ✅ ❤️ 👍 👏), in its display order.
const kQuickReactions = ChatReactionEmoji.quick;

/// Full palette used by the expanded reaction grid: the 112-emoji library in
/// its canonical order. The shortcuts also stay in their original slots.
const kReactionPalette = ChatReactionEmoji.all;

/// One entry of the long-press action card.
class MessageActionItem {
  const MessageActionItem({
    required this.iconAsset,
    required this.label,
    required this.onSelected,
    this.danger = false,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onSelected;
  final bool danger;
}

/// Shows Figma's long-press surface.
///
/// The message itself is re-rendered inside the overlay — [messagePreview] —
/// so the reaction bar above it and the action card below it always fit,
/// however close to a screen edge the message was. The page behind is blurred
/// and washed with white, matching the Figma frame.
Future<void> showMessageActions(
  BuildContext context, {
  required bool outgoing,
  required Widget messagePreview,
  required List<MessageActionItem> items,
  required List<MessageActionItem> moreItems,
  required ValueChanged<String> onReact,
  required String moreLabel,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'message actions',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (context, _, __) => _MessageActionSurface(
      outgoing: outgoing,
      messagePreview: messagePreview,
      items: items,
      moreItems: moreItems,
      onReact: onReact,
      moreLabel: moreLabel,
    ),
  );
}

class _MessageActionSurface extends StatefulWidget {
  const _MessageActionSurface({
    required this.outgoing,
    required this.messagePreview,
    required this.items,
    required this.moreItems,
    required this.onReact,
    required this.moreLabel,
  });

  final bool outgoing;
  final Widget messagePreview;
  final List<MessageActionItem> items;
  final List<MessageActionItem> moreItems;
  final ValueChanged<String> onReact;
  final String moreLabel;

  @override
  State<_MessageActionSurface> createState() => _MessageActionSurfaceState();
}

class _MessageActionSurfaceState extends State<_MessageActionSurface> {
  bool _expanded = false;
  bool _showMore = false;

  /// Figma: BACKGROUND_BLUR radius 30 on the page behind the surface.
  static const _blurSigma = 15.0;

  @override
  Widget build(BuildContext context) {
    final alignment =
        widget.outgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Blurred, washed-out page behind the floating content.
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: _blurSigma,
                  sigmaY: _blurSigma,
                ),
                child: ColoredBox(
                  color: ChatTheme.overlayWash,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: alignment,
                    children: [
                      if (_expanded)
                        _ExpandedPalette(
                          onReact: _react,
                          onClose: () => setState(() => _expanded = false),
                        )
                      else
                        _QuickReactionBar(
                          onReact: _react,
                          onExpand: () => setState(() => _expanded = true),
                        ),
                      const SizedBox(height: 12),
                      // The long-pressed message, copied into the overlay.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: screenWidth * .82,
                        ),
                        child: widget.messagePreview,
                      ),
                      const SizedBox(height: 12),
                      // Figma: "More" opens a second card beside the first,
                      // shifted 50pt down, 4pt apart.
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.outgoing && _showMore) ...[
                            Padding(
                              padding: const EdgeInsets.only(top: 50),
                              child: _ActionCard(
                                items: widget.moreItems,
                                width: 150,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          _ActionCard(
                            items: widget.items,
                            // Figma keeps the "More" row in the main card
                            // while the second card is open.
                            showMore: true,
                            moreLabel: widget.moreLabel,
                            onMore: () =>
                                setState(() => _showMore = !_showMore),
                          ),
                          if (!widget.outgoing && _showMore) ...[
                            const SizedBox(width: 4),
                            Padding(
                              padding: const EdgeInsets.only(top: 50),
                              child: _ActionCard(
                                items: widget.moreItems,
                                width: 150,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _react(String emoji) {
    Navigator.of(context).maybePop();
    widget.onReact(emoji);
  }
}

class _QuickReactionBar extends StatelessWidget {
  const _QuickReactionBar({required this.onReact, required this.onExpand});

  final ValueChanged<String> onReact;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: ChatTheme.sheetBackground,
        borderRadius: BorderRadius.circular(40),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          for (final emoji in kQuickReactions)
            Expanded(
              child: GestureDetector(
                key: ValueKey('reaction-quick-$emoji'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onReact(emoji),
                child: SizedBox(
                  height: 40,
                  child: Center(
                    child: ReactionEmoji(emoji: emoji, size: 26),
                  ),
                ),
              ),
            ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onExpand,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: Icon(
                  Icons.add,
                  size: 22,
                  color: ChatTheme.incomingText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandedPalette extends StatelessWidget {
  const _ExpandedPalette({required this.onReact, required this.onClose});

  final ValueChanged<String> onReact;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: ChatTheme.sheetBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                for (final emoji in kQuickReactions)
                  Expanded(
                    child: GestureDetector(
                      key: ValueKey('reaction-quick-$emoji'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onReact(emoji),
                      child: Center(
                        child: ReactionEmoji(emoji: emoji, size: 26),
                      ),
                    ),
                  ),
                SizedBox(
                  width: 40,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onClose,
                    child: Icon(
                      Icons.close,
                      size: 20,
                      color: ChatTheme.incomingText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: .5, color: ChatTheme.divider),
          Expanded(
            child: GridView.count(
              crossAxisCount: 7,
              padding: const EdgeInsets.only(top: 8),
              children: [
                for (final emoji in kReactionPalette)
                  GestureDetector(
                    key: ValueKey('reaction-palette-$emoji'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onReact(emoji),
                    child: Center(
                      child: ReactionEmoji(emoji: emoji, size: 24),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.items,
    this.width = 160,
    this.showMore = false,
    this.onMore,
    this.moreLabel = 'More',
  });

  final List<MessageActionItem> items;
  final double width;
  final bool showMore;
  final VoidCallback? onMore;
  final String moreLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ChatTheme.sheetBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items) _row(context, item),
          if (showMore && onMore != null)
            _MoreRow(onTap: onMore!, label: moreLabel),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, MessageActionItem item) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        Navigator.of(context).maybePop();
        item.onSelected();
      },
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/${item.iconAsset}',
                  package: 'chatkit',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    item.danger ? ChatTheme.danger : ChatTheme.incomingText,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  color:
                      item.danger ? ChatTheme.danger : ChatTheme.incomingText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.onTap, required this.label});

  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/act_more.svg',
                  package: 'chatkit',
                  width: 16,
                  height: 3,
                  colorFilter: ColorFilter.mode(
                    ChatTheme.incomingText,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  color: ChatTheme.incomingText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the reaction panel in its own overlay, exactly like the long-press
/// surface: the page behind is blurred, the panel sits above the message and
/// the message itself is re-rendered underneath.
Future<void> showReactionPanel(
  BuildContext context, {
  required bool outgoing,
  required Widget messagePreview,
  required ValueChanged<String> onReact,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'reactions',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (context, _, __) => _ReactionPanelSurface(
      outgoing: outgoing,
      messagePreview: messagePreview,
      onReact: onReact,
    ),
  );
}

class _ReactionPanelSurface extends StatelessWidget {
  const _ReactionPanelSurface({
    required this.outgoing,
    required this.messagePreview,
    required this.onReact,
  });

  final bool outgoing;
  final Widget messagePreview;
  final ValueChanged<String> onReact;

  static const _blurSigma = 15.0;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: _blurSigma,
                  sigmaY: _blurSigma,
                ),
                child: ColoredBox(
                  color: ChatTheme.overlayWash,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: outgoing
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      _ReactionPanel(
                        onReact: (emoji) {
                          Navigator.of(context).maybePop();
                          onReact(emoji);
                        },
                        onClose: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(height: 12),
                      ConstrainedBox(
                        constraints:
                            BoxConstraints(maxWidth: screenWidth * .82),
                        child: messagePreview,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma: 378x240 white sheet (r28) with a 40pt quick row, a hairline and a
/// 7-column palette of 40pt cells.
class _ReactionPanel extends StatelessWidget {
  const _ReactionPanel({required this.onReact, required this.onClose});

  final ValueChanged<String> onReact;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 24).clamp(0.0, 378.0);
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: ChatTheme.sheetBackground,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (final emoji in kQuickReactions)
                Expanded(
                  child: GestureDetector(
                    key: ValueKey('reaction-quick-$emoji'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onReact(emoji),
                    child: SizedBox(
                      height: 40,
                      child: Center(
                        child: ReactionEmoji(emoji: emoji, size: 26),
                      ),
                    ),
                  ),
                ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: SvgPicture.asset(
                      'assets/icons/act_panel_toggle.svg',
                      package: 'chatkit',
                      width: 14,
                      height: 14,
                      colorFilter: ColorFilter.mode(
                        ChatTheme.incomingText,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          Container(
            height: .5,
            margin: const EdgeInsets.symmetric(vertical: 8),
            color: ChatTheme.divider,
          ),
          SizedBox(
            height: 168,
            child: GridView.count(
              crossAxisCount: 7,
              children: [
                for (final emoji in kReactionPalette)
                  GestureDetector(
                    key: ValueKey('reaction-palette-$emoji'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onReact(emoji),
                    child: Center(
                      child: ReactionEmoji(emoji: emoji, size: 26),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
