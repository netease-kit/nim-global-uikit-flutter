// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'conversation_list_state.dart';
import 'reporting.dart';

/// Loads, merges and sorts the conversation list.
class ConversationListController extends AsyncNotifier<ConversationListState> {
  static const _pageSize = 100;

  ConversationRepository get _repository =>
      ref.read(conversationRepositoryProvider);

  MentionStore get _mentionStore => ref.read(mentionStoreProvider);

  PresenceRepository get _presenceRepository =>
      ref.read(presenceRepositoryProvider);

  String? _accountId;
  Set<String> _mentioned = <String>{};
  Map<String, bool> _presence = <String, bool>{};

  @override
  Future<ConversationListState> build() async {
    reportConversationKitInitialized();
    final repository = _repository;
    final presenceRepository = _presenceRepository;
    final mentionStore = _mentionStore;

    _accountId = ref.watch(currentAccountIdProvider);
    _presence = Map<String, bool>.of(presenceRepository.cachedStatuses);

    final changesSubscription = repository.changes.listen(_onChange);
    final presenceSubscription = presenceRepository.changes.listen(_onPresence);
    final mentionSubscription =
        mentionStore.mentionedConversationChanges.listen(_onMention);
    ref.listen<int>(syncRevisionProvider, (_, __) {
      unawaited(_reload());
    });
    ref.onDispose(() {
      unawaited(changesSubscription.cancel());
      unawaited(presenceSubscription.cancel());
      unawaited(mentionSubscription.cancel());
    });

    final accountId = _accountId;
    _mentioned = accountId == null
        ? <String>{}
        : await mentionStore.loadMentionedConversationIds(accountId);

    final page = await repository.loadPage(offset: 0, limit: _pageSize);
    return ConversationListState(
      items: _decorate(page.items),
      nextOffset: page.offset,
      finished: page.finished,
    );
  }

  /// Loads the next page when the list approaches its end.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.loadingMore || current.finished) {
      return;
    }
    state = AsyncData(
      current.copyWith(loadingMore: true, clearError: true),
    );
    try {
      final page = await _repository.loadPage(
        offset: current.nextOffset,
        limit: _pageSize,
      );
      if (page.items.isEmpty && page.finished) {
        state = AsyncData(
          current.copyWith(
            finished: true,
            nextOffset: page.offset,
            loadingMore: false,
            clearError: true,
          ),
        );
        return;
      }
      final merged = _merge(current.items, page.items);
      state = AsyncData(
        ConversationListState(
          items: merged,
          nextOffset: page.offset,
          finished: page.finished,
        ),
      );
    } catch (error) {
      state = AsyncData(
        current.copyWith(loadingMore: false, error: error),
      );
    }
  }

  /// Retries the first page after an initial load error.
  Future<void> retry() async {
    state = const AsyncLoading<ConversationListState>();
    state = await AsyncValue.guard(_loadInitial);
  }

  /// Subscribes to online-state updates for the visible p2p conversations.
  Future<void> subscribeVisible(Set<String> targetIds) async {
    if (targetIds.isEmpty) {
      return;
    }
    await _presenceRepository.subscribe(targetIds);
  }

  /// Clears the unread badge and mention flag locally as soon as the chat page
  /// opens. The SDK clear happens in the chat page; this keeps the list row
  /// correct even before its conversation-changed event arrives.
  void markRead(String conversationId) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final index = current.items.indexWhere(
      (item) => item.conversationId == conversationId,
    );
    if (index < 0) {
      return;
    }
    final item = current.items[index];
    if (item.unreadCount == 0 && !item.mentioned) {
      return;
    }
    final items = List<ConversationSummary>.of(current.items);
    items[index] = item.copyWith(unreadCount: 0, mentioned: false);
    state = AsyncData(current.copyWith(items: items, clearError: true));
    // Drop the tab badge immediately; the SDK's total-unread event will
    // reconcile the authoritative value shortly after.
    if (item.unreadCount > 0) {
      final total = ref.read(totalUnreadCountProvider);
      final next = total - item.unreadCount;
      ref.read(totalUnreadCountProvider.notifier).state = next < 0 ? 0 : next;
    }
  }

  /// Pins or unpins [conversation].
  Future<void> setPinned(
    ConversationSummary conversation,
    bool pinned,
  ) async {
    await _repository.setPinned(conversation.conversationId, pinned);
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final items = List<ConversationSummary>.of(current.items);
    final index = items.indexWhere(
      (item) => item.conversationId == conversation.conversationId,
    );
    if (index >= 0) {
      items[index] = items[index].copyWith(pinned: pinned);
      _sort(items);
      state = AsyncData(current.copyWith(items: items, clearError: true));
    }
  }

  /// Mutes or unmutes [conversation].
  Future<void> setMuted(
    ConversationSummary conversation,
    bool muted,
  ) async {
    await _repository.setMuted(
      conversation.conversationId,
      muted,
      kind: conversation.kind,
    );
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final items = List<ConversationSummary>.of(current.items);
    final index = items.indexWhere(
      (item) => item.conversationId == conversation.conversationId,
    );
    if (index >= 0) {
      items[index] = items[index].copyWith(muted: muted);
      state = AsyncData(current.copyWith(items: items, clearError: true));
    }
  }

  /// Deletes [conversation] and clears its mention state.
  Future<void> delete(ConversationSummary conversation) async {
    await _repository.delete(
      conversation.conversationId,
      clearMessages: true,
    );
    await ref
        .read(chatCoreBootstrapProvider)
        .clearConversation(conversation.conversationId);
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final items = current.items
        .where((item) => item.conversationId != conversation.conversationId)
        .toList(growable: false);
    state = AsyncData(current.copyWith(items: items, clearError: true));
  }

  Future<ConversationListState> _loadInitial() async {
    final accountId = _accountId;
    _mentioned = accountId == null
        ? <String>{}
        : await _mentionStore.loadMentionedConversationIds(accountId);
    final page = await _repository.loadPage(offset: 0, limit: _pageSize);
    return ConversationListState(
      items: _decorate(page.items),
      nextOffset: page.offset,
      finished: page.finished,
    );
  }

  Future<void> _reload() async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    try {
      final next = await _loadInitial();
      state = AsyncData(next);
    } catch (error) {
      state = AsyncData(current.copyWith(error: error));
    }
  }

  void _onChange(ConversationChange change) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final items = List<ConversationSummary>.of(current.items);
    switch (change) {
      case ConversationCreated(:final conversation):
      case ConversationUpdated(:final conversation):
        final decorated = _decorateOne(conversation);
        final index = items.indexWhere(
          (item) => item.conversationId == decorated.conversationId,
        );
        if (index >= 0) {
          items[index] = decorated;
        } else {
          items.add(decorated);
        }
      case ConversationDeleted():
        items.removeWhere(
          (item) => item.conversationId == change.conversationId,
        );
    }
    _sort(items);
    state = AsyncData(current.copyWith(items: items, clearError: true));
  }

  void _onPresence(Map<String, bool> statuses) {
    _presence = Map<String, bool>.of(statuses);
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final items = current.items
        .map(
          (item) => item.kind == ConversationKind.p2p
              ? item.copyWith(online: _presence[item.targetId] ?? false)
              : item,
        )
        .toList(growable: false);
    state = AsyncData(current.copyWith(items: items));
  }

  void _onMention(String _) {
    unawaited(_refreshMentions());
  }

  Future<void> _refreshMentions() async {
    final accountId = _accountId;
    if (accountId == null) {
      return;
    }
    final mentioned =
        await _mentionStore.loadMentionedConversationIds(accountId);
    _mentioned = mentioned;
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final items = current.items
        .map(
          (item) => item.copyWith(
            mentioned: _mentioned.contains(item.conversationId),
          ),
        )
        .toList(growable: false);
    state = AsyncData(current.copyWith(items: items));
  }

  List<ConversationSummary> _decorate(List<ConversationSummary> items) {
    return items.map(_decorateOne).toList(growable: false)..sort(_compare);
  }

  ConversationSummary _decorateOne(ConversationSummary conversation) {
    return conversation.copyWith(
      mentioned: _mentioned.contains(conversation.conversationId),
      online: conversation.kind == ConversationKind.p2p
          ? _presence[conversation.targetId] ?? false
          : false,
    );
  }

  List<ConversationSummary> _merge(
    List<ConversationSummary> current,
    List<ConversationSummary> next,
  ) {
    final byId = <String, ConversationSummary>{
      for (final item in current) item.conversationId: item,
    };
    for (final item in next) {
      byId[item.conversationId] = _decorateOne(item);
    }
    final merged = byId.values.toList(growable: false)..sort(_compare);
    return merged;
  }

  void _sort(List<ConversationSummary> items) {
    items.sort(_compare);
  }

  int _compare(ConversationSummary a, ConversationSummary b) {
    if (a.pinned != b.pinned) {
      return a.pinned ? -1 : 1;
    }
    final time = b.lastMessageAt.compareTo(a.lastMessageAt);
    if (time != 0) {
      return time;
    }
    return a.conversationId.compareTo(b.conversationId);
  }
}

/// Provides the conversation list state.
final conversationListControllerProvider =
    AsyncNotifierProvider<ConversationListController, ConversationListState>(
  ConversationListController.new,
);
