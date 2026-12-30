// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../../chat_theme.dart';

/// Group introduction placed under the group settings header.
///
/// The introduction is plain text. It collapses to three lines when the full
/// text does not fit, shows a "More" action at the end of the last line, and
/// expands in place when the action is tapped. Short introductions show no
/// action at all.
class GroupIntroText extends StatefulWidget {
  const GroupIntroText({
    super.key,
    required this.text,
    required this.moreLabel,
  });

  final String text;
  final String moreLabel;

  @override
  State<GroupIntroText> createState() => _GroupIntroTextState();
}

class _GroupIntroTextState extends State<GroupIntroText> {
  static const int _collapsedLines = 3;

  bool _expanded = false;

  @override
  void didUpdateWidget(covariant GroupIntroText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _expanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 15,
      height: 1.5,
      color: ChatTheme.labelText,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        if (!overflows) {
          return Text(
            widget.text,
            key: const ValueKey('group-settings-intro-text'),
            style: style,
          );
        }

        return AnimatedSize(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: Stack(
            children: [
              Text(
                widget.text,
                key: const ValueKey('group-settings-intro-text'),
                maxLines: _expanded ? null : _collapsedLines,
                overflow:
                    _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: style,
              ),
              if (!_expanded)
                PositionedDirectional(
                  end: 0,
                  bottom: 0,
                  child: TextButton(
                    key: const ValueKey('group-settings-intro-more'),
                    onPressed: () => setState(() => _expanded = true),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsetsDirectional.only(start: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: ChatTheme.groupPageBackground,
                    ),
                    child: Text(
                      widget.moreLabel,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.5,
                        color: ChatTheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
