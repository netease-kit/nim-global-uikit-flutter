// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'avatar.dart';
import 'chat_sender_identity.dart';
import 'chat_theme.dart';
import 'conversation_id.dart';
import 'figma_circle_button.dart';

/// The read/unread member lists of one outgoing group message.
///
/// Mirrors the domestic `ChatMessageAckPage`: two tabs with the member counts
/// and the reader/non-reader avatars and names. The 60pt glass header, the two
/// equal-width underline tabs and the 64pt member rows follow Figma
/// `24657-15729`: 12pt side padding, 17pt member names and #EEF0F6 dividers.
class ChatReadStatusPage extends ConsumerStatefulWidget {
  const ChatReadStatusPage({
    super.key,
    required this.conversationId,
    required this.messageId,
    this.initialDetail,
  });

  final String conversationId;
  final String messageId;

  /// Detail already loaded when the user tapped the receipt mark. When null
  /// (for example a deep link) the page loads it itself.
  final ChatTeamMessageReceiptDetail? initialDetail;

  @override
  ConsumerState<ChatReadStatusPage> createState() => _ChatReadStatusPageState();
}

class _ChatReadStatusPageState extends ConsumerState<ChatReadStatusPage> {
  ChatTeamMessageReceiptDetail? _detail;
  bool _loading = false;
  bool _failed = false;
  bool _readTab = true;

  String get _teamId => conversationTargetId(widget.conversationId);

  @override
  void initState() {
    super.initState();
    _detail = widget.initialDetail;
    if (_detail == null) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final repository = ref.read(chatReadReceiptRepositoryProvider);
      if (repository is! ChatTeamMessageReceiptDetailRepository) {
        throw StateError('Read receipt detail is not supported');
      }
      final detail =
          await (repository as ChatTeamMessageReceiptDetailRepository)
              .teamReceiptDetail(widget.messageId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final detail = _detail;
    return Scaffold(
      backgroundColor: ChatTheme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _ReadStatusHeader(
              title: localizations.messageReadStatus,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            if (detail != null)
              _ReadStatusTabs(
                readCount: detail.readAccountIds.length,
                unreadCount: detail.unreadAccountIds.length,
                readSelected: _readTab,
                onSelected: (read) => setState(() => _readTab = read),
              ),
            Expanded(child: _buildContent(localizations)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ChatKitLocalizations localizations) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed || _detail == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              localizations.loadFailed,
              style: TextStyle(
                color: ChatTheme.secondaryText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _load,
              child: Text(localizations.retry),
            ),
          ],
        ),
      );
    }
    final detail = _detail!;
    final accounts = _readTab ? detail.readAccountIds : detail.unreadAccountIds;
    if (accounts.isEmpty) {
      return Center(
        child: Text(
          _readTab ? localizations.allUnread : localizations.allRead,
          key: const ValueKey('read-status-empty'),
          style: TextStyle(
            color: ChatTheme.secondaryText,
            fontSize: 14,
          ),
        ),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      itemCount: accounts.length,
      itemBuilder: (context, index) {
        final accountId = accounts[index];
        return _ReadStatusMemberRow(
          key: ValueKey('read-status-member-$accountId'),
          teamId: _teamId,
          accountId: accountId,
        );
      },
    );
  }
}

class _ReadStatusHeader extends StatelessWidget {
  const _ReadStatusHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 56),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ChatTheme.incomingText,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
          PositionedDirectional(
            start: 12,
            child: FigmaCircleButton(
              key: const ValueKey('read-status-back'),
              asset: 'chat_back.svg',
              onPressed: onBack,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadStatusTabs extends StatelessWidget {
  const _ReadStatusTabs({
    required this.readCount,
    required this.unreadCount,
    required this.readSelected,
    required this.onSelected,
  });

  final int readCount;
  final int unreadCount;
  final bool readSelected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Container(
        height: 41,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: ChatTheme.groupDivider),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _ReadStatusTabButton(
                key: const ValueKey('read-status-tab-read'),
                label: localizations.readCount(readCount),
                selected: readSelected,
                onTap: () => onSelected(true),
              ),
            ),
            Expanded(
              child: _ReadStatusTabButton(
                key: const ValueKey('read-status-tab-unread'),
                label: localizations.unreadCount(unreadCount),
                selected: !readSelected,
                onTap: () => onSelected(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadStatusTabButton extends StatelessWidget {
  const _ReadStatusTabButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? ChatTheme.incomingText : Colors.transparent,
              width: 1,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? ChatTheme.incomingText : ChatTheme.headerSubtitle,
            fontSize: 15,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _ReadStatusMemberRow extends ConsumerWidget {
  const _ReadStatusMemberRow({
    super.key,
    required this.teamId,
    required this.accountId,
  });

  final String teamId;
  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final identity = ref
        .watch(
          chatSenderIdentityProvider(
            ChatSenderLookup(teamId: teamId, accountId: accountId),
          ),
        )
        .valueOrNull;
    final name = identity?.name ?? accountId;
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        child: Row(
          children: [
            ChatAvatar(
              title: identity?.avatarLabel ?? accountId,
              avatarUrl: identity?.avatarUrl,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 64,
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: ChatTheme.groupDivider),
                  ),
                ),
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ChatTheme.incomingText,
                    fontSize: 17,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
