// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';

import '../../avatar.dart';
import '../../chat_theme.dart';
import '../../settings/invite_button.dart';

/// The five-slot member strip under the Members card header.
///
/// The first slot is always the add entry; the remaining four show member
/// avatars with a single-line ellipsised name. Figma `23617-8416`: 44pt
/// avatars, 56pt chips, 13pt labels and a solid add disc.
class MemberStrip extends StatelessWidget {
  const MemberStrip({
    super.key,
    required this.members,
    required this.addLabel,
    this.canAdd = true,
    this.onAdd,
  });

  final List<TeamMemberBrief> members;
  final String addLabel;
  final bool canAdd;
  final VoidCallback? onAdd;

  static const int _slots = 5;

  @override
  Widget build(BuildContext context) {
    final shown = members.take(_slots - 1).toList(growable: false);
    // Keep all five Figma slots so a short roster stays left-aligned next to
    // the add entry. With `spaceBetween` and only a few children, the last
    // member would be pushed to the far right edge of the card.
    final children = <Widget>[
      _Chip(
        label: addLabel,
        child: InviteButton(
          label: addLabel,
          size: 44,
          filled: true,
          enabled: canAdd,
          onTap: onAdd,
        ),
      ),
      for (final member in shown)
        _Chip(
          label: member.name,
          child: ChatAvatar(
            title: member.name,
            avatarUrl: member.avatarUrl,
            size: 44,
          ),
        ),
    ];
    while (children.length < _slots) {
      children.add(const SizedBox(width: 56));
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: children,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          child,
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.2,
              color: ChatTheme.incomingText,
            ),
          ),
        ],
      ),
    );
  }
}
