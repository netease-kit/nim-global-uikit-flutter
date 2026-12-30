// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'conversation_list_controller.dart';
import 'conversation_list_state.dart';
import '../l10n/generated/conversation_kit_localizations.dart';
import 'widgets/conversation_action_sheet.dart';
import 'widgets/conversation_delete_sheet.dart';
import 'widgets/conversation_header.dart';
import 'widgets/conversation_theme.dart';
import 'widgets/conversation_list_item.dart';
import 'widgets/conversation_plus_menu.dart';
import 'widgets/conversation_search_page.dart';
import 'widgets/conversation_status_view.dart';
import 'widgets/conversation_swipe_row.dart';

/// The mobile conversation list page.
class ConversationPage extends ConsumerStatefulWidget {
  /// Creates a conversation list page.
  const ConversationPage({super.key});

  @override
  ConsumerState<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends ConsumerState<ConversationPage> {
  static const _itemExtent = 64.0;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    if (_scrollController.position.extentAfter < 200) {
      ref.read(conversationListControllerProvider.notifier).loadMore();
    }
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification) {
      _subscribeVisible();
    }
    return false;
  }

  void _subscribeVisible() {
    final state = ref.read(conversationListControllerProvider).valueOrNull;
    if (state == null || state.items.isEmpty || !_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    final first = (position.pixels / _itemExtent)
        .floor()
        .clamp(0, state.items.length - 1)
        .toInt();
    final last = ((position.pixels + position.viewportDimension) / _itemExtent)
        .ceil()
        .clamp(0, state.items.length)
        .toInt();
    final targetIds = <String>{};
    for (var index = first; index < last; index++) {
      final conversation = state.items[index];
      if (conversation.kind == ConversationKind.p2p) {
        targetIds.add(conversation.targetId);
      }
    }
    if (targetIds.isNotEmpty) {
      ref
          .read(conversationListControllerProvider.notifier)
          .subscribeVisible(targetIds);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(conversationListControllerProvider);
    return Scaffold(
      backgroundColor: ConversationTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            ConversationHeader(
              onSearch: _openSearch,
              onMenuAction: _onMenuAction,
            ),
            Expanded(
              child: asyncState.when(
                data: (state) => state.items.isEmpty
                    ? const ConversationEmptyState()
                    : _buildList(state),
                loading: () => const ConversationLoadingState(),
                error: (error, stackTrace) => ConversationErrorState(
                  onRetry: () => ref
                      .read(conversationListControllerProvider.notifier)
                      .retry(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(ConversationListState state) {
    final localizations = ConversationKitLocalizations.of(context)!;
    return NotificationListener<ScrollNotification>(
      onNotification: _onScrollNotification,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverFixedExtentList(
            itemExtent: _itemExtent,
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final conversation = state.items[index];
                return ConversationSwipeRow(
                  key: ValueKey(conversation.conversationId),
                  muted: conversation.muted,
                  pinned: conversation.pinned,
                  onMute: () => _toggleMuted(conversation),
                  onPin: () => _togglePinned(conversation),
                  onDelete: () => _deleteFromSwipe(conversation),
                  rowBuilder: (context, backgroundColor, dividerOpacity) =>
                      ConversationListItem(
                    conversation: conversation,
                    backgroundColor: backgroundColor,
                    dividerOpacity: dividerOpacity,
                    onTap: () => _openChat(conversation),
                    onLongPress: () => _showActions(conversation),
                  ),
                );
              },
              childCount: state.items.length,
            ),
          ),
          if (state.loadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
          if (state.error != null && !state.loadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: TextButton(
                    onPressed: () => ref
                        .read(conversationListControllerProvider.notifier)
                        .loadMore(),
                    child: Text(localizations.retry),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openSearch() {
    // The Figma search page (friends + teams) replaces the old message search.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ConversationSearchPage(
          onOpenConversation: (conversationId, title) {
            final kind = conversationId.startsWith('team') ? 'team' : 'p2p';
            unawaited(_enterChat(conversationId, kind));
          },
        ),
      ),
    );
  }

  void _onMenuAction(ConversationMenuAction action) {
    if (!_ensureConnected()) {
      return;
    }
    switch (action) {
      case ConversationMenuAction.addFriend:
        context.pushNamed(UIKitRouteNames.addFriend);
      case ConversationMenuAction.joinGroup:
        context.pushNamed(UIKitRouteNames.joinGroup);
      case ConversationMenuAction.discussionGroup:
        context.pushNamed(
          UIKitRouteNames.discussionGroup,
          queryParameters: const {UIKitRouteParams.maxMembers: '200'},
        );
      case ConversationMenuAction.advancedGroup:
        context.pushNamed(
          UIKitRouteNames.advancedGroup,
          queryParameters: const {UIKitRouteParams.maxMembers: '200'},
        );
    }
  }

  Future<void> _openChat(ConversationSummary conversation) {
    return _enterChat(conversation.conversationId, conversation.kind.name);
  }

  /// Shared entry flow for the list and the search results: clear the row
  /// badge immediately, drop the mention state, then open the chat page.
  Future<void> _enterChat(
      String conversationId, String conversationType) async {
    final bootstrap = ref.read(chatCoreBootstrapProvider);
    bootstrap.setActiveConversation(conversationId);
    ref
        .read(conversationListControllerProvider.notifier)
        .markRead(conversationId);
    await bootstrap.clearConversation(conversationId);
    if (!mounted) {
      return;
    }
    await context.pushNamed(
      UIKitRouteNames.chat,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.conversationType: conversationType,
      },
    );
    bootstrap.setActiveConversation(null);
  }

  /// 左滑「置顶」：reuses the same controller path as the action sheet.
  Future<void> _togglePinned(ConversationSummary conversation) async {
    if (!_ensureConnected()) return;
    try {
      await ref
          .read(conversationListControllerProvider.notifier)
          .setPinned(conversation, !conversation.pinned);
    } catch (_) {
      if (mounted) {
        _showSnack(ConversationKitLocalizations.of(context)!.pinFailed);
      }
    }
  }

  /// 左滑「免打扰」：toggles the mute state and updates the row badge.
  Future<void> _toggleMuted(ConversationSummary conversation) async {
    if (!_ensureConnected()) return;
    try {
      await ref
          .read(conversationListControllerProvider.notifier)
          .setMuted(conversation, !conversation.muted);
    } catch (_) {
      if (mounted) {
        _showSnack(ConversationKitLocalizations.of(context)!.muteFailed);
      }
    }
  }

  /// 左滑「删除」：asks for confirmation, then deletes.
  Future<void> _deleteFromSwipe(ConversationSummary conversation) async {
    final confirmed = await _confirmDelete(conversation);
    if (!confirmed || !mounted || !_ensureConnected()) return;
    try {
      await ref
          .read(conversationListControllerProvider.notifier)
          .delete(conversation);
    } catch (_) {
      if (mounted) {
        _showSnack(ConversationKitLocalizations.of(context)!.deleteFailed);
      }
    }
  }

  Future<void> _showActions(ConversationSummary conversation) async {
    final action = await showConversationActionSheet(context, conversation);
    if (!mounted || action == null || !_ensureConnected()) {
      return;
    }
    switch (action) {
      case ConversationAction.togglePin:
        try {
          await ref
              .read(conversationListControllerProvider.notifier)
              .setPinned(conversation, !conversation.pinned);
        } catch (_) {
          if (mounted) {
            _showSnack(ConversationKitLocalizations.of(context)!.pinFailed);
          }
        }
      case ConversationAction.delete:
        final confirmed = await _confirmDelete(conversation);
        if (!confirmed || !mounted) {
          return;
        }
        try {
          await ref
              .read(conversationListControllerProvider.notifier)
              .delete(conversation);
        } catch (_) {
          if (mounted) {
            _showSnack(ConversationKitLocalizations.of(context)!.deleteFailed);
          }
        }
    }
  }

  Future<bool> _confirmDelete(ConversationSummary conversation) async {
    return showConversationDeleteSheet(
      context,
      title: conversation.title,
    );
  }

  bool _ensureConnected() {
    final connected = ref.read(connectionStatusProvider);
    if (!connected) {
      _showSnack(
        ConversationKitLocalizations.of(context)!.networkUnavailable,
      );
    }
    return connected;
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
