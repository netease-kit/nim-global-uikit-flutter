// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../../chat_theme.dart';

/// A white rounded card with a 17pt title and hairline dividers.
///
/// Mirrors the Figma `23617-8416` cards: radius 20, 8/12pt padding, an 8pt
/// gap under the title row and 12pt between cards (the gap is owned by the
/// page, not the card).
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.title,
    this.trailing,
    this.onTitleTap,
    required this.children,
    this.padding = const EdgeInsets.all(12),
    this.showRowDividers = true,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onTitleTap;
  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  /// The group settings home draws only the divider under the card title;
  /// secondary pages keep hairlines between every row.
  final bool showRowDividers;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0 && showRowDividers) rows.add(const _CardDivider());
      rows.add(children[i]);
    }
    final trailingWidget = trailing;
    return Container(
      decoration: BoxDecoration(
        color: ChatTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTitleTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: ChatTheme.groupDivider),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                          color: ChatTheme.incomingText,
                        ),
                      ),
                    ),
                    if (trailingWidget != null) trailingWidget,
                  ],
                ),
              ),
            ),
          ),
          if (rows.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
        ],
      ),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: .5, color: ChatTheme.groupDivider);
  }
}

/// The red text card at the bottom of the settings page.
class DangerCard extends StatelessWidget {
  const DangerCard({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ChatTheme.cardBackground,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                style: TextStyle(fontSize: 15, color: ChatTheme.danger),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
