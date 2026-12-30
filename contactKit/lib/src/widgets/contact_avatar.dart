// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';

import '../contact_theme.dart';

/// A rounded avatar with a text fallback and an optional online dot.
class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    super.key,
    required this.accountId,
    required this.title,
    this.avatarUrl,
    this.size = 40,
    this.showOnline = false,
    this.online = false,
  });

  final String accountId;
  final String title;
  final String? avatarUrl;
  final double size;
  final bool showOnline;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final url = avatarUrl;
    final showDot = showOnline;
    // Figma: 16pt dot with a 2pt white ring on the 80pt profile avatar.
    final dotSize = (size * 0.2).clamp(10.0, 16.0);
    final dotBorder = dotSize >= 16 ? 2.0 : 1.5;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: url == null
                  ? _fallback()
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _fallback(),
                    ),
            ),
          ),
          if (showDot)
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                width: dotSize,
                height: dotSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: online ? ContactTheme.online : ContactTheme.offline,
                  border: Border.all(color: Colors.white, width: dotBorder),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _fallback() {
    return ColoredBox(
      color: ContactTheme.avatarColorFor(accountId),
      child: Center(
        child: Text(
          _initials(title),
          maxLines: 1,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.35,
            fontWeight: FontWeight.w600,
            height: 1.2,
          ),
        ),
      ),
    );
  }

  /// Figma shows two initials (first and last word) on contact avatars.
  String _initials(String value) {
    final words = value
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) {
      return '?';
    }
    if (words.length == 1) {
      return String.fromCharCode(words.first.runes.first).toUpperCase();
    }
    final first = String.fromCharCode(words.first.runes.first);
    final last = String.fromCharCode(words.last.runes.first);
    return '$first$last'.toUpperCase();
  }
}
