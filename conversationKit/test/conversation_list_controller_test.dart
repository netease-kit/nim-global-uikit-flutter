// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:conversation_kit/conversation_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('markRead clears the unread badge and mention on the row', () async {
    final repository = _FakeConversationRepository();
    final mentionStore = InMemoryMentionStore();
    await mentionStore.markMentioned(
      accountId: 'me',
      conversationId: 'p2p:a1',
      messageId: 'm1',
    );
    final container = ProviderContainer(
      overrides: [
        conversationRepositoryProvider.overrideWithValue(repository),
        presenceRepositoryProvider.overrideWithValue(
          _FakePresenceRepository(),
        ),
        mentionStoreProvider.overrideWithValue(mentionStore),
        currentAccountIdProvider.overrideWith((ref) => 'me'),
      ],
    );
    addTearDown(container.dispose);

    final initial =
        await container.read(conversationListControllerProvider.future);
    expect(initial.items.single.unreadCount, 3);
    expect(initial.items.single.mentioned, true);
    container.read(totalUnreadCountProvider.notifier).state = 5;

    container
        .read(conversationListControllerProvider.notifier)
        .markRead('p2p:a1');

    final state =
        container.read(conversationListControllerProvider).valueOrNull!;
    expect(state.items.single.unreadCount, 0);
    expect(state.items.single.mentioned, false);
    expect(container.read(totalUnreadCountProvider), 2);
  });

  test('setMuted updates the muted flag on the row', () async {
    final repository = _FakeConversationRepository();
    final container = ProviderContainer(
      overrides: [
        conversationRepositoryProvider.overrideWithValue(repository),
        presenceRepositoryProvider.overrideWithValue(
          _FakePresenceRepository(),
        ),
        mentionStoreProvider.overrideWithValue(InMemoryMentionStore()),
        currentAccountIdProvider.overrideWith((ref) => 'me'),
      ],
    );
    addTearDown(container.dispose);

    final initial =
        await container.read(conversationListControllerProvider.future);
    expect(initial.items.single.muted, false);

    await container
        .read(conversationListControllerProvider.notifier)
        .setMuted(initial.items.single, true);

    final state =
        container.read(conversationListControllerProvider).valueOrNull!;
    expect(state.items.single.muted, true);
    expect(repository.mutedCalls, [('p2p:a1', true, ConversationKind.p2p)]);
  });
}

class _FakeConversationRepository implements ConversationRepository {
  final mutedCalls = <(String, bool, ConversationKind?)>[];

  @override
  Stream<ConversationChange> get changes => const Stream.empty();

  @override
  Stream<int> get totalUnreadChanges => const Stream.empty();

  @override
  Future<ConversationPageResult> loadPage({
    required int offset,
    required int limit,
  }) async {
    return ConversationPageResult(
      items: [
        ConversationSummary(
          conversationId: 'p2p:a1',
          kind: ConversationKind.p2p,
          targetId: 'a1',
          title: 'Alice',
          avatarUrl: null,
          preview: const ConversationMessagePreview(
            kind: MessagePreviewKind.text,
            text: 'hello',
          ),
          lastMessageAt: DateTime(2026),
          unreadCount: 3,
          muted: false,
          pinned: false,
          mentioned: false,
          online: false,
        ),
      ],
      offset: 0,
      finished: true,
    );
  }

  @override
  Future<int> loadTotalUnread() async => 0;

  @override
  Future<void> enterConversation(String conversationId) async {}

  @override
  Future<void> leaveConversation(String conversationId) async {}

  @override
  Future<void> setPinned(String conversationId, bool pinned) async {}

  @override
  Future<ConversationSummary?> loadConversation(String conversationId) async {
    return null;
  }

  @override
  Future<bool> isMuted(String conversationId) async => false;

  @override
  Future<void> setMuted(
    String conversationId,
    bool muted, {
    ConversationKind? kind,
  }) async {
    mutedCalls.add((conversationId, muted, kind));
  }

  @override
  Future<void> delete(
    String conversationId, {
    required bool clearMessages,
  }) async {}
}

class _FakePresenceRepository implements PresenceRepository {
  @override
  Map<String, bool> get cachedStatuses => const {};

  @override
  Stream<Map<String, bool>> get changes => const Stream.empty();

  @override
  Future<void> subscribe(Set<String> accountIds) async {}

  @override
  Future<void> reset() async {}

  @override
  Future<void> dispose() async {}
}
