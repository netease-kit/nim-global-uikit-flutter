// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_theme.dart';

/// Builds the moving row card of a [ConversationSwipeRow].
///
/// The card background and the divider opacity follow the swipe progress so
/// the row visually turns into the Figma card while it is being revealed.
typedef ConversationSwipeRowBuilder = Widget Function(
  BuildContext context,
  Color backgroundColor,
  double dividerOpacity,
);

/// A conversation row that reveals mute, pin and delete actions on a left swipe.
///
/// Figma: the row slides left as a `#F0F2F5` card with a 20pt radius and
/// reveals three 40pt circles - mute/unmute, pin/unpin and delete - with a
/// 10pt gap, inset 8pt from the page edges.
class ConversationSwipeRow extends StatefulWidget {
  /// Creates a swipeable conversation row.
  const ConversationSwipeRow({
    super.key,
    required this.rowBuilder,
    required this.muted,
    required this.pinned,
    required this.onMute,
    required this.onPin,
    required this.onDelete,
  });

  /// Builds the row card for the current swipe progress.
  final ConversationSwipeRowBuilder rowBuilder;

  /// Whether the conversation is currently muted.
  final bool muted;

  /// Whether the conversation is currently pinned.
  final bool pinned;

  /// Called when the mute action is tapped.
  final VoidCallback onMute;

  /// Called when the pin action is tapped.
  final VoidCallback onPin;

  /// Called when the delete action is tapped.
  final VoidCallback onDelete;

  @override
  State<ConversationSwipeRow> createState() => _ConversationSwipeRowState();
}

class _ConversationSwipeRowState extends State<ConversationSwipeRow> {
  /// Gap + three buttons + two inner gaps: the distance the card travels.
  static const _revealDistance = ConversationTheme.swipeActionGap +
      ConversationTheme.swipeActionSize +
      ConversationTheme.swipeActionGap +
      ConversationTheme.swipeActionSize +
      ConversationTheme.swipeActionGap +
      ConversationTheme.swipeActionSize;

  static const _settleDuration = Duration(milliseconds: 180);
  static const _flingVelocity = 300.0;

  double _offset = 0;
  bool _open = false;
  bool _dragging = false;

  void _onDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragging = true;
      _offset = (_offset + details.delta.dx).clamp(-_revealDistance, 0.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final bool open;
    if (velocity.abs() > _flingVelocity) {
      open = velocity < 0;
    } else {
      open = _offset < -_revealDistance / 2;
    }
    _settle(open: open);
  }

  void _settle({required bool open}) {
    setState(() {
      _dragging = false;
      _open = open;
      _offset = open ? -_revealDistance : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    final progress = (-_offset / _revealDistance).clamp(0.0, 1.0).toDouble();
    final base = widget.pinned
        ? ConversationTheme.pinnedBackground
        : ConversationTheme.rowBackground;
    final background =
        Color.lerp(base, ConversationTheme.swipeBackground, progress)!;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _open ? () => _settle(open: false) : null,
      onHorizontalDragStart: (_) => setState(() => _dragging = true),
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      onHorizontalDragCancel: () =>
          _settle(open: _offset < -_revealDistance / 2),
      child: SizedBox(
        height: ConversationTheme.rowHeight,
        child: Stack(
          children: [
            Positioned.fill(
              child: Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: ConversationTheme.listHorizontalInset,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SwipeAction(
                        color: widget.muted
                            ? ConversationTheme.swipeUnmute
                            : ConversationTheme.swipeMute,
                        icon:
                            widget.muted ? 'conv_unmute.svg' : 'conv_mute.svg',
                        label: widget.muted
                            ? localizations.unmute
                            : localizations.mute,
                        onTap: () {
                          _settle(open: false);
                          widget.onMute();
                        },
                      ),
                      const SizedBox(width: ConversationTheme.swipeActionGap),
                      _SwipeAction(
                        color: widget.pinned
                            ? ConversationTheme.swipeUnpin
                            : ConversationTheme.swipePin,
                        icon: widget.pinned ? 'conv_unpin.svg' : 'conv_pin.svg',
                        label: widget.pinned
                            ? localizations.unpin
                            : localizations.pin,
                        onTap: () {
                          _settle(open: false);
                          widget.onPin();
                        },
                      ),
                      const SizedBox(width: ConversationTheme.swipeActionGap),
                      _SwipeAction(
                        color: ConversationTheme.swipeDelete,
                        icon: 'conv_delete.svg',
                        label: localizations.delete,
                        onTap: () {
                          _settle(open: false);
                          widget.onDelete();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedContainer(
              duration: _dragging ? Duration.zero : _settleDuration,
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(_offset, 0, 0),
              child: AbsorbPointer(
                absorbing: _open,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ConversationTheme.listHorizontalInset,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      ConversationTheme.swipeCardRadius,
                    ),
                    child: widget.rowBuilder(context, background, 1 - progress),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SwipeAction extends StatelessWidget {
  const _SwipeAction({
    required this.color,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Color color;
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: ConversationTheme.swipeActionSize,
            height: ConversationTheme.swipeActionSize,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/$icon',
                package: 'conversation_kit',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
