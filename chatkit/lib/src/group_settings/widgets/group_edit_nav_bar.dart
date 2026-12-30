// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../chat_theme.dart';
import '../../figma_circle_button.dart';
import '../../../l10n/generated/chatkit_localizations.dart';

/// Header shared by the group text editors.
///
/// Figma `24461-20954` / `24461-20830`: a 44pt glass back circle, a centred
/// 17pt title and a 72x44 glass "Done" capsule anchored on the trailing edge.
class GroupEditNavBar extends StatelessWidget {
  const GroupEditNavBar({
    super.key,
    required this.title,
    this.showDone = false,
    this.doneEnabled = false,
    this.onDone,
  });

  final String title;
  final bool showDone;
  final bool doneEnabled;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('group-edit-nav'),
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 20),
              child: FigmaCircleButton(
                key: const ValueKey('group-edit-back'),
                asset: 'chat_back.svg',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 92),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: ChatTheme.incomingText,
              ),
            ),
          ),
          if (showDone)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 20),
                child: _GlassDoneButton(
                  onPressed: doneEnabled ? onDone : null,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GlassDoneButton extends StatelessWidget {
  const _GlassDoneButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = ChatKitLocalizations.of(context)!;
    return SizedBox(
      width: 72,
      height: 44,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  ChatTheme.glassGradientStart,
                  ChatTheme.glassGradientEnd,
                ],
              ),
              border: Border.all(
                color: ChatTheme.glassBorder,
                width: .8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .12),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: TextButton(
                key: const ValueKey('group-edit-done'),
                onPressed: onPressed,
                style: TextButton.styleFrom(
                  minimumSize: const Size(72, 44),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: ChatTheme.primary,
                  disabledForegroundColor: ChatTheme.secondaryText,
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  textStyle: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
                ),
                child: Text(l10n.done),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
