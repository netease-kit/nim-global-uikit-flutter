// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_theme.dart';

/// Actions available from the top-right plus menu.
enum ConversationMenuAction {
  /// Opens the add-friend flow.
  addFriend,

  /// Opens the join-group flow.
  joinGroup,

  /// Opens the discussion-group (讨论组) flow.
  discussionGroup,

  /// Opens the advanced-group (高级群) flow.
  advancedGroup,
}

/// Opens the Figma plus menu anchored to the top-right button.
///
/// The menu is a 200pt white card with a 20pt radius that sits under the
/// button, aligned to its trailing edge (Figma places it 20pt from the right
/// screen edge). The barrier is transparent so the page stays visible.
Future<ConversationMenuAction?> showConversationPlusMenu(
  BuildContext context, {
  required RenderBox anchor,
}) {
  final overlay = Overlay.of(context).context.findRenderObject();
  if (overlay is! RenderBox || !anchor.hasSize) {
    return Future<ConversationMenuAction?>.value();
  }
  final anchorRect = MatrixUtils.transformRect(
    anchor.getTransformTo(overlay),
    Offset.zero & anchor.size,
  );
  final screen = overlay.size;
  final maxLeft = math.max(
    8.0,
    screen.width - ConversationTheme.menuWidth - 8.0,
  );
  final left = (anchorRect.right - ConversationTheme.menuWidth)
      .clamp(8.0, maxLeft)
      .toDouble();
  // Figma puts the card one point inside the 40pt tap target, i.e. about 8pt
  // below the 24pt icon.
  final top = anchorRect.bottom - 1;
  return showGeneralDialog<ConversationMenuAction>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 120),
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return Stack(
        children: [
          Positioned(
            left: left,
            top: top,
            child: ConversationPlusMenu(
              onSelected: (action) => Navigator.of(dialogContext).pop(action),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}

/// The Figma top-right menu card: 200pt wide, 20pt radius, 12/16pt padding,
/// 32pt icons and 16pt labels.
class ConversationPlusMenu extends StatelessWidget {
  /// Creates the plus menu card.
  const ConversationPlusMenu({super.key, required this.onSelected});

  /// Called with the selected action.
  final ValueChanged<ConversationMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    return Container(
      width: ConversationTheme.menuWidth,
      decoration: BoxDecoration(
        color: ConversationTheme.menuBackground,
        borderRadius: BorderRadius.circular(ConversationTheme.menuRadius),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MenuEntry(
                icon: 'menu_add_friend.svg',
                label: localizations.addFriend,
                onTap: () => onSelected(ConversationMenuAction.addFriend),
              ),
              const SizedBox(height: 2),
              _MenuEntry(
                icon: 'menu_join_group.svg',
                label: localizations.joinGroup,
                onTap: () => onSelected(ConversationMenuAction.joinGroup),
              ),
              const SizedBox(height: 2),
              _MenuEntry(
                icon: 'menu_discussion.svg',
                label: localizations.discussionGroup,
                onTap: () => onSelected(ConversationMenuAction.discussionGroup),
              ),
              const SizedBox(height: 2),
              _MenuEntry(
                icon: 'menu_advanced.svg',
                label: localizations.advancedGroup,
                onTap: () => onSelected(ConversationMenuAction.advancedGroup),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuEntry extends StatelessWidget {
  const _MenuEntry({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(ConversationTheme.menuItemRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ConversationTheme.menuItemRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/$icon',
                package: 'conversation_kit',
                width: 32,
                height: 32,
                colorFilter: ColorFilter.mode(
                  ConversationTheme.menuContent,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      color: ConversationTheme.menuContent,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
