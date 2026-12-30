// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'chat_theme.dart';

/// Domestic `maxReceiptNum`: groups with this many members or more do not
/// show per-message read receipts.
const int chatTeamReceiptMaxMembers = 100;

/// The read state rendered next to one of my own messages.
///
/// Figma (group chat, node `23448-6535`; message frame `23448-6537`) puts a
/// receipt mark at the bottom-left of every outgoing bubble:
///
/// * a direct chat shows a green check once the peer has read the message and
///   a grey check while it is still unread;
/// * a group chat shows a circular progress ring while only some members have
///   read it and switches to the green check once everyone has read it.
///   While someone is still unread, tapping the mark opens the read/unread
///   member list (the domestic `ChatMessageAckPage`).
///
/// The group ring follows Figma sublayer `23448-6537;23450-7129`: a 16pt box
/// holding an #EDF0F6 disc at 80%, a 4pt-radius progress pie (#269244) and a
/// 1pt ring at a 5.5pt radius (#269244 once someone has read, #C1C8D1 while
/// nobody has).
class ChatReadStatus extends StatelessWidget {
  const ChatReadStatus({
    super.key,
    required this.isGroup,
    required this.readCount,
    required this.totalCount,
    this.onTap,
  });

  /// Whether the conversation is a group chat.
  final bool isGroup;

  /// How many members have read the message (0 or 1 for a direct chat).
  final int readCount;

  /// How many members can read the message (1 for a direct chat).
  final int totalCount;

  /// Opens the read/unread member list. Only set for group messages that
  /// still have unread members, matching the domestic client.
  final VoidCallback? onTap;

  bool get _isRead => readCount > 0;

  bool get _isFullyRead => totalCount > 0 && readCount >= totalCount;

  @override
  Widget build(BuildContext context) {
    final mark = _buildMark();
    final onTap = this.onTap;
    if (onTap == null) {
      return mark;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: mark,
    );
  }

  Widget _buildMark() {
    if (!isGroup) {
      // Single chat: a check that turns from grey to green once read.
      return _Check(
        key: ValueKey(
          _isRead ? 'chat-receipt-read' : 'chat-receipt-unread',
        ),
        color: _isRead ? ChatTheme.p2pReceiptRead : ChatTheme.receiptUnread,
      );
    }
    if (_isFullyRead) {
      return const _Check(
        key: ValueKey('chat-receipt-read'),
        color: ChatTheme.receiptRead,
      );
    }
    return CustomPaint(
      key: ValueKey(
        _isRead ? 'chat-receipt-group-partial' : 'chat-receipt-group-unread',
      ),
      size: const Size.square(16),
      painter: _ReceiptRingPainter(
        // A group of 0 members has no meaningful fraction; show the empty ring.
        progress: totalCount > 0 ? readCount / totalCount : 0,
        unread: !_isRead,
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 16,
      child: SvgPicture.asset(
        'assets/icons/chat_receipt_check.svg',
        package: 'chatkit',
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}

/// Draws the Figma partial-read ring: a light disc, a green pie for the read
/// fraction, and a green border. With no reads the border is grey instead.
class _ReceiptRingPainter extends CustomPainter {
  _ReceiptRingPainter({required this.progress, required this.unread});

  /// Read fraction in the range 0..1.
  final double progress;
  final bool unread;

  @override
  void paint(Canvas canvas, Size size) {
    // The Figma mark is an 11pt outer circle and an 8pt progress pie centred
    // in its 16pt box, leaving the 1.5pt light gap seen in the design.
    final center = size.center(Offset.zero);
    final ringRadius = size.shortestSide * (5.5 / 16);
    final pieRadius = size.shortestSide * (4 / 16);

    canvas.drawCircle(
      center,
      ringRadius,
      Paint()..color = ChatTheme.receiptRingBackground,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: pieRadius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        true,
        Paint()..color = ChatTheme.receiptRead,
      );
    }
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = unread ? ChatTheme.receiptUnread : ChatTheme.receiptRead,
    );
  }

  @override
  bool shouldRepaint(covariant _ReceiptRingPainter oldDelegate) {
    return progress != oldDelegate.progress || unread != oldDelegate.unread;
  }
}
