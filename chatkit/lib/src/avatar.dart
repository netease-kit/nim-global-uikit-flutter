// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import 'chat_theme.dart';

/// Round avatar with an initials fallback when there is no picture.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.title,
    required this.avatarUrl,
    this.size,
    this.initials,
    this.backgroundColor,
  });

  /// Display name used for the initials fallback.
  final String title;
  final String? avatarUrl;
  final double? size;

  /// Explicit initials text; defaults to [initialsOf] of [title].
  final String? initials;

  /// Explicit fallback circle colour; defaults to the brand colour.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final dimension = size ?? ChatTheme.avatarSize;
    final value = avatarUrl;
    return ClipOval(
      child: SizedBox(
        width: dimension,
        height: dimension,
        child: value == null || value.isEmpty
            ? _InitialsAvatar(
                label: title,
                size: dimension,
                initials: initials,
                backgroundColor: backgroundColor,
              )
            : Image.network(
                value,
                fit: BoxFit.cover,
                // A broken URL must not leave a blank hole in the layout.
                errorBuilder: (_, __, ___) => _InitialsAvatar(
                  label: title,
                  size: dimension,
                  initials: initials,
                  backgroundColor: backgroundColor,
                ),
              ),
      ),
    );
  }
}

/// Solid brand circle with the contact's initials, as in Figma's hidden
/// "no avatar" variant.
class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({
    required this.label,
    required this.size,
    this.initials,
    this.backgroundColor,
  });

  final String label;
  final double size;
  final String? initials;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: backgroundColor ?? ChatTheme.primary,
      child: Center(
        child: Text(
          initials ?? initialsOf(label),
          maxLines: 1,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * .38,
            height: 1.1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Up to two characters: the initials of the first two words for Latin labels
/// ("Lucas Reed" -> "LR"), otherwise the first two characters ("沈一静" -> "沈一").
String initialsOf(String label) {
  final trimmed = label.trim();
  if (trimmed.isEmpty) return '?';
  if (RegExp(r'[A-Za-z]').hasMatch(trimmed)) {
    final words = trimmed
        .split(RegExp(r'[\s_\-]+'))
        .where((word) => word.trim().isNotEmpty);
    final buffer = StringBuffer();
    for (final word in words.take(2)) {
      final first = word.trim()[0];
      if (RegExp(r'[A-Za-z0-9]').hasMatch(first)) buffer.write(first);
    }
    if (buffer.isNotEmpty) return buffer.toString().toUpperCase();
  }
  return String.fromCharCodes(trimmed.runes.take(2));
}
