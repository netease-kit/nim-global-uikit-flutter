// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_theme.dart';

/// Shows the delete confirmation bottom sheet for one conversation.
///
/// Figma `24124-14046`: a white sheet with a 20pt top radius over a 40% black
/// barrier, a centered title and message, then a destructive `Delete` pill
/// followed by a `Cancel` pill.
Future<bool> showConversationDeleteSheet(
  BuildContext context, {
  required String title,
}) async {
  final localizations = ConversationKitLocalizations.of(context)!;
  final confirmed = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x66000000),
    elevation: 0,
    enableDrag: false,
    builder: (sheetContext) => _DeleteConfirmSheet(
      title: localizations.deleteChatTitle,
      message: localizations.deleteChatMessage(title),
      deleteLabel: localizations.delete,
      cancelLabel: localizations.cancel,
    ),
  );
  return confirmed ?? false;
}

class _DeleteConfirmSheet extends StatelessWidget {
  const _DeleteConfirmSheet({
    required this.title,
    required this.message,
    required this.deleteLabel,
    required this.cancelLabel,
  });

  final String title;
  final String message;
  final String deleteLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ConversationTheme.menuBackground,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ConversationTheme.primaryText,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: ConversationTheme.primaryText,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              left: false,
              right: false,
              minimum: const EdgeInsets.only(bottom: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _SheetActionButton(
                      label: deleteLabel,
                      foregroundColor: ConversationTheme.unread,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 16),
                    _SheetActionButton(
                      label: cancelLabel,
                      foregroundColor: ConversationTheme.primaryText,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetActionButton extends StatelessWidget {
  const _SheetActionButton({
    required this.label,
    required this.foregroundColor,
    required this.onTap,
  });

  final String label;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: Material(
        color: ConversationTheme.sheetButtonBackground,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 17,
                height: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
