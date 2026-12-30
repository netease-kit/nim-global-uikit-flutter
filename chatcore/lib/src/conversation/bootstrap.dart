// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nim_core_v2/nim_core.dart';

import '../reporting.dart';
import 'conversation_repository.dart';
import 'mention_tracker.dart';
import 'providers.dart';

/// Starts the shared chat-core services after NIM login and stops them on logout.
class ChatCoreBootstrap {
  /// Creates a bootstrap bound to the current Riverpod scope.
  ChatCoreBootstrap(this._ref);

  final Ref _ref;
  bool _started = false;
  MentionTracker? _mentionTracker;
  Timer? _unreadDebounce;
  final _subscriptions = <StreamSubscription<dynamic>>[];

  /// The mention tracker, available after [start] completes.
  MentionTracker? get mentionTracker => _mentionTracker;

  /// Starts mention tracking, connection state and unread-count listeners.
  Future<void> start(String accountId) async {
    reportChatCoreInitialized();
    initializeUIKitReporter();
    if (_started) {
      return;
    }
    _started = true;
    _ref.read(currentAccountIdProvider.notifier).state = accountId;
    _mentionTracker = MentionTracker(
      accountId: accountId,
      store: _ref.read(mentionStoreProvider),
    )..start();

    final connectionRepository = _ref.read(connectionRepositoryProvider);
    final connected = await connectionRepository.isConnected();
    if (!_started) {
      return;
    }
    _ref.read(connectionStatusProvider.notifier).state = connected;
    _subscriptions.add(
      connectionRepository.changes.listen((connected) {
        _ref.read(connectionStatusProvider.notifier).state = connected;
      }),
    );

    final conversationRepository = _ref.read(conversationRepositoryProvider);
    await _refreshTotalUnread(conversationRepository);
    _subscriptions.add(
      conversationRepository.totalUnreadChanges.listen((_) {
        _unreadDebounce?.cancel();
        _unreadDebounce = Timer(const Duration(milliseconds: 250), () {
          _refreshTotalUnread(conversationRepository);
        });
      }),
    );

    _subscriptions.add(
      NimCore.instance.localConversationService.onSyncFinished.listen((_) {
        _bumpSyncRevision();
      }),
    );
    _subscriptions.add(
      NimCore.instance.loginService.onDataSync.listen((event) {
        if (event.type == NIMDataSyncType.nimDataSyncMain &&
            event.state == NIMDataSyncState.nimDataSyncStateCompleted) {
          _bumpSyncRevision();
        }
      }),
    );
  }

  Future<void> _refreshTotalUnread(
    ConversationRepository conversationRepository,
  ) async {
    try {
      final total = await conversationRepository.loadTotalUnread();
      if (_started) {
        _ref.read(totalUnreadCountProvider.notifier).state = total;
      }
    } catch (_) {
      // Keep the previous value; the next event or sync will retry.
    }
  }

  void _bumpSyncRevision() {
    final current = _ref.read(syncRevisionProvider);
    _ref.read(syncRevisionProvider.notifier).state = current + 1;
  }

  /// Sets the conversation currently open in the chat page.
  void setActiveConversation(String? conversationId) {
    _mentionTracker?.setActiveConversation(conversationId);
  }

  /// Clears mention state for [conversationId].
  Future<void> clearConversation(String conversationId) async {
    await _mentionTracker?.clearConversation(conversationId);
  }

  /// Stops all shared services.
  Future<void> stop() async {
    _started = false;
    _unreadDebounce?.cancel();
    _unreadDebounce = null;
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _mentionTracker?.stop();
    _mentionTracker = null;
    await _ref.read(presenceRepositoryProvider).reset();
    _ref.read(currentAccountIdProvider.notifier).state = null;
    _ref.read(totalUnreadCountProvider.notifier).state = 0;
    _ref.read(connectionStatusProvider.notifier).state = false;
  }

  /// Releases this bootstrap and its services.
  Future<void> dispose() async {
    await stop();
  }
}
