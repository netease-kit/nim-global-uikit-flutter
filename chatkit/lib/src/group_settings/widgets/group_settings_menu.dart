// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../chat_theme.dart';

/// The popup anchored under the group settings "more" button.
///
/// Figma `23635-13179`: a 220pt white card with 20pt corners, 12pt padding,
/// a 2pt gap between items and 48pt rows (32pt icon + 6pt gap + 17pt label).
class GroupSettingsMenu extends StatelessWidget {
  const GroupSettingsMenu({super.key, required this.items});

  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) children.add(const SizedBox(height: 2));
      children.add(items[i]);
    }
    return Container(
      key: const ValueKey('group-settings-menu'),
      width: 220,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ChatTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            offset: Offset(0, 2),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// One tappable row inside [GroupSettingsMenu].
class GroupSettingsMenuItem extends StatelessWidget {
  const GroupSettingsMenuItem({
    super.key,
    required this.asset,
    required this.label,
    required this.onTap,
  });

  /// File name under `assets/icons/`.
  final String asset;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              SvgPicture.asset(
                'assets/icons/$asset',
                package: 'chatkit',
                width: 32,
                height: 32,
                colorFilter: ColorFilter.mode(
                  ChatTheme.incomingText,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 17,
                    height: 1.5,
                    fontWeight: FontWeight.w400,
                    color: ChatTheme.incomingText,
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
