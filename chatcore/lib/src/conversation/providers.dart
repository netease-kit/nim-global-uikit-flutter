// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'bootstrap.dart';
import 'connection_repository.dart';
import 'conversation_repository.dart';
import 'mention_store.dart';
import 'presence_repository.dart';

/// Provides conversation reads, writes and change events.
final conversationRepositoryProvider = Provider<ConversationRepository>((ref) {
  final repository = NimConversationRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Optional host-provided mention persistence implementation.
final mentionStoreOverrideProvider = Provider<MentionStore?>((ref) => null);

/// Provides mention persistence, preferring a host override when supplied.
final mentionStoreProvider = Provider<MentionStore>((ref) {
  final override = ref.watch(mentionStoreOverrideProvider);
  if (override != null) {
    return override;
  }
  final store = SqfliteMentionStore();
  ref.onDispose(() {
    unawaited(store.dispose());
  });
  return store;
});

/// Provides p2p online-state subscriptions.
final presenceRepositoryProvider = Provider<PresenceRepository>((ref) {
  final repository = NimPresenceRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Provides NIM connection state.
final connectionRepositoryProvider = Provider<ConnectionRepository>((ref) {
  final repository = NimConnectionRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// The current account ID after NIM login.
final currentAccountIdProvider = StateProvider<String?>((_) => null);

/// The current total unread count across all conversations.
final totalUnreadCountProvider = StateProvider<int>((_) => 0);

/// Whether NIM is currently connected to the server.
final connectionStatusProvider = StateProvider<bool>((_) => false);

/// Increments whenever NIM data sync or conversation sync completes.
final syncRevisionProvider = StateProvider<int>((_) => 0);

/// Provides the shared chat-core bootstrap.
final chatCoreBootstrapProvider = Provider<ChatCoreBootstrap>((ref) {
  final bootstrap = ChatCoreBootstrap(ref);
  ref.onDispose(() {
    unawaited(bootstrap.dispose());
  });
  return bootstrap;
});
