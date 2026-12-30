// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../chat_theme.dart';

/// One row inside a settings card.
///
/// Extracted from the single chat settings page so the group settings pages can
/// share the same metrics: 46pt tall, 16pt horizontal padding and an optional
/// trailing widget (value text, chevron or [PillSwitch]).
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.height = 46,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.titleStyle,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Paints the title in the danger colour and skips the trailing slot.
  final bool danger;
  final double height;
  final EdgeInsetsGeometry padding;

  /// Overrides the default 16pt label style, for pages that need 15pt.
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final trailingWidget = trailing;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: padding,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle ??
                      TextStyle(
                        fontSize: 16,
                        color: danger ? ChatTheme.danger : ChatTheme.labelText,
                      ),
                ),
              ),
              if (trailingWidget != null) trailingWidget,
            ],
          ),
        ),
      ),
    );
  }
}
