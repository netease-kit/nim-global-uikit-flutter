// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'avatar.dart';
import 'chat_message_text.dart';
import 'chat_sender_identity.dart';
import 'chat_theme.dart';
import 'figma_circle_button.dart';

/// Lists the pinned messages of one conversation.
///
/// Figma node `23904-19799`: glass back button, centered `Pinned` title and
/// gray pinned-message cards. Tapping a card returns its message id so the
/// caller can open the chat and locate the message.
class PinPage extends ConsumerStatefulWidget {
  const PinPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<PinPage> createState() => _PinPageState();
}

class _PinPageState extends ConsumerState<PinPage> {
  late Future<List<ChatMessage>> _future;
  StreamSubscription<PinChange>? _changes;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _changes = ref.read(pinRepositoryProvider).detailedChanges.listen((change) {
      if (mounted &&
          (change.conversationId == null ||
              change.conversationId == widget.conversationId)) {
        setState(() => _future = _load());
      }
    });
  }

  Future<List<ChatMessage>> _load() {
    return ref
        .read(pinRepositoryProvider)
        .loadPinnedMessages(widget.conversationId);
  }

  void _retry() {
    setState(() => _future = _load());
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: ChatTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _PinHeader(
              title: localizations.pinnedMessages,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: FutureBuilder<List<ChatMessage>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(localizations.loadFailed),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _retry,
                            child: Text(localizations.retry),
                          ),
                        ],
                      ),
                    );
                  }
                  final messages = snapshot.data ?? const <ChatMessage>[];
                  if (messages.isEmpty) {
                    return Center(
                      child: Text(
                        localizations.noPinnedMessages,
                        style: TextStyle(
                          fontSize: 14,
                          color: ChatTheme.secondaryText,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: messages.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      return _PinnedMessageCard(
                        conversationId: widget.conversationId,
                        message: message,
                        onTap: () {
                          if (context.canPop()) {
                            context.pop<String>(message.id);
                          } else {
                            Navigator.of(context).pop(message.id);
                          }
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinHeader extends StatelessWidget {
  const _PinHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: FigmaCircleButton(
                asset: 'chat_back.svg',
                onPressed: onBack,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: ChatTheme.incomingText,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinnedMessageCard extends ConsumerWidget {
  const _PinnedMessageCard({
    required this.conversationId,
    required this.message,
    required this.onTap,
  });

  final String conversationId;
  final ChatMessage message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ChatKitLocalizations.of(context)!;
    final identity = ref
        .watch(
          chatMessageSenderProvider(
            ChatMessageSenderLookup(
              conversationId: conversationId,
              accountId: message.senderId,
            ),
          ),
        )
        .valueOrNull;
    final name = identity?.name ?? message.senderName ?? message.senderId;
    final avatarLabel =
        identity?.avatarLabel ?? message.senderName ?? message.senderId;
    final avatarUrl = identity?.avatarUrl ?? message.senderAvatar;
    final preview = chatMessagePreviewText(message, localizations);
    return Material(
      color: ChatTheme.pinnedCardBackground,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: 4,
                  end: 24,
                ),
                child: Row(
                  children: [
                    ChatAvatar(
                      title: avatarLabel,
                      avatarUrl: avatarUrl,
                      size: 40,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ChatTheme.incomingText,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatPinTime(message.timestamp, context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ChatTheme.secondaryText,
                              fontSize: 13,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: ChatTheme.groupDivider),
              const SizedBox(height: 10),
              Text(
                preview,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ChatTheme.labelText,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatPinTime(DateTime time, BuildContext context) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return '${DateFormat.MMMMd(locale).format(time)}, '
        '${DateFormat.jm(locale).format(time)}';
  } catch (_) {
    return '${DateFormat.MMMMd().format(time)}, '
        '${DateFormat.jm().format(time)}';
  }
}
