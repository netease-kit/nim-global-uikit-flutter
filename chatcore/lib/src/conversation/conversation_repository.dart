// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'conversation_mapper.dart';
import 'models.dart';

/// Reads and mutates conversations for the UI Kit.
abstract interface class ConversationRepository {
  /// Loads one page of conversations.
  Future<ConversationPageResult> loadPage({
    required int offset,
    required int limit,
  });

  /// Loads the sum of unread counts for all conversations.
  Future<int> loadTotalUnread();

  /// Marks [conversationId] as open: clears its unread count and tells NIM it
  /// is the conversation whose messages are currently being read.
  Future<void> enterConversation(String conversationId);

  /// Releases [conversationId] when its chat page closes. Clears any messages
  /// that arrived while it was open and resets NIM's current conversation only
  /// when no newer chat page has taken over.
  Future<void> leaveConversation(String conversationId);

  /// Pins or unpins a conversation.
  Future<void> setPinned(String conversationId, bool pinned);

  /// Loads a single conversation, or `null` when it is not stored locally.
  Future<ConversationSummary?> loadConversation(String conversationId);

  /// Whether the conversation currently has notifications muted.
  Future<bool> isMuted(String conversationId);

  /// Mutes or unmutes the conversation.
  ///
  /// [kind] is the authoritative conversation type from the SDK. When omitted
  /// it is derived from [conversationId].
  Future<void> setMuted(
    String conversationId,
    bool muted, {
    ConversationKind? kind,
  });

  /// Deletes a conversation, optionally clearing its messages.
  Future<void> delete(String conversationId, {required bool clearMessages});

  /// Conversation creation, update and deletion events.
  Stream<ConversationChange> get changes;

  /// Total unread count changes.
  Stream<int> get totalUnreadChanges;
}

/// A [ConversationRepository] backed by the local NIM conversation service.
class NimConversationRepository implements ConversationRepository {
  /// Creates a repository backed by the local NIM conversation service.
  NimConversationRepository() {
    _conversationService = NimCore.instance.localConversationService;
    _subscriptions.add(
      _conversationService.onConversationCreated.listen((conversation) {
        _changes
            .add(ConversationCreated(ConversationMapper.fromNim(conversation)));
      }),
    );
    _subscriptions.add(
      _conversationService.onConversationChanged.listen((conversations) {
        for (final conversation in conversations) {
          _changes.add(
            ConversationUpdated(ConversationMapper.fromNim(conversation)),
          );
        }
      }),
    );
    _subscriptions.add(
      _conversationService.onConversationDeleted.listen((conversationIds) {
        for (final conversationId in conversationIds) {
          _changes.add(ConversationDeleted(conversationId));
        }
      }),
    );
    _subscriptions.add(
      _conversationService.onTotalUnreadCountChanged.listen(_totalUnread.add),
    );
  }

  late final V2NIMLocalConversationService _conversationService;
  final _changes = StreamController<ConversationChange>.broadcast();
  final _totalUnread = StreamController<int>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Stream<ConversationChange> get changes => _changes.stream;

  @override
  Stream<int> get totalUnreadChanges => _totalUnread.stream;

  @override
  Future<ConversationPageResult> loadPage({
    required int offset,
    required int limit,
  }) async {
    final result =
        await _conversationService.getConversationList(offset, limit);
    if (!result.isSuccess || result.data == null) {
      throw ConversationException(
        result.code,
        result.errorDetails ?? 'Failed to load conversations',
      );
    }
    final page = result.data!;
    return ConversationPageResult(
      items: (page.conversationList ?? const <NIMConversation>[])
          .map(ConversationMapper.fromNim)
          .toList(growable: false),
      offset: page.offset,
      finished: page.finished,
    );
  }

  @override
  Future<int> loadTotalUnread() async {
    final result = await _conversationService.getTotalUnreadCount();
    if (!result.isSuccess || result.data == null) {
      throw ConversationException(
        result.code,
        result.errorDetails ?? 'Failed to load the total unread count',
      );
    }
    return result.data!;
  }

  /// The chat page currently open, used to avoid resetting NIM's current
  /// conversation when an older page is disposed after a newer one opened.
  String? _activeConversationId;

  /// Serialises enter/leave updates so a very fast open-then-back cannot land
  /// its "set current" call after the page already cleared it.
  Future<void> _activeOperation = Future<void>.value();

  Future<void> _runActiveOperation(Future<void> Function() operation) {
    final next = _activeOperation.then((_) => operation());
    _activeOperation = next.catchError((_) {});
    return next;
  }

  @override
  Future<void> enterConversation(String conversationId) {
    return _runActiveOperation(() async {
      _activeConversationId = conversationId;
      try {
        await _clearUnread(conversationId);
      } catch (_) {
        // A failed clear must not stop the chat from opening; the exit pass
        // retries before the list is shown again.
      }
      final result =
          await _conversationService.setCurrentConversation(conversationId);
      _ensureSuccess(result, 'Failed to set the current conversation');
    });
  }

  @override
  Future<void> leaveConversation(String conversationId) {
    return _runActiveOperation(() async {
      // Clear again so messages that arrived while the page was open never
      // leave a badge behind when the list is shown.
      try {
        await _clearUnread(conversationId);
      } catch (_) {
        // The next conversation event or list refresh reconciles the badge.
      }
      if (_activeConversationId != conversationId) {
        return;
      }
      _activeConversationId = null;
      final result = await _conversationService.setCurrentConversation('');
      _ensureSuccess(result, 'Failed to clear the current conversation');
    });
  }

  Future<void> _clearUnread(String conversationId) async {
    final result =
        await _conversationService.clearUnreadCountByIds([conversationId]);
    _ensureSuccess(result, 'Failed to clear the unread count');
    // NIM does not always publish a change for a local unread clear. Emit the
    // refreshed conversation and total ourselves so every entry point (list,
    // search, contact profile, notification) updates immediately.
    await _publishConversation(conversationId);
    await _publishTotalUnread();
  }

  Future<void> _publishConversation(String conversationId) async {
    try {
      final result = await _conversationService.getConversation(conversationId);
      if (result.isSuccess && result.data != null) {
        _changes.add(
          ConversationUpdated(ConversationMapper.fromNim(result.data!)),
        );
      }
    } catch (_) {
      // The list will reconcile from the next SDK event.
    }
  }

  Future<void> _publishTotalUnread() async {
    try {
      final result = await _conversationService.getTotalUnreadCount();
      if (result.isSuccess && result.data != null) {
        _totalUnread.add(result.data!);
      }
    } catch (_) {
      // The bootstrap keeps the previous total until the next event.
    }
  }

  void _ensureSuccess<T>(NIMResult<T> result, String message) {
    if (!result.isSuccess) {
      throw ConversationException(
        result.code,
        result.errorDetails ?? message,
      );
    }
  }

  @override
  Future<void> setPinned(String conversationId, bool pinned) async {
    final result = await _conversationService.stickTopConversation(
      conversationId,
      pinned,
    );
    if (!result.isSuccess) {
      throw ConversationException(
        result.code,
        result.errorDetails ?? 'Failed to update the pinned state',
      );
    }
  }

  @override
  Future<ConversationSummary?> loadConversation(String conversationId) async {
    final result = await _conversationService.getConversation(conversationId);
    if (!result.isSuccess || result.data == null) return null;
    return ConversationMapper.fromNim(result.data!);
  }

  @override
  Future<bool> isMuted(String conversationId) async {
    final result = await NimCore.instance.settingsService
        .getConversationMuteStatus(conversationId);
    if (!result.isSuccess) return false;
    return result.data ?? false;
  }

  @override
  Future<void> setMuted(
    String conversationId,
    bool muted, {
    ConversationKind? kind,
  }) async {
    final target = ConversationMapper.targetIdOf(conversationId);
    final resolvedKind = kind ?? ConversationMapper.kindOf(conversationId);
    final NIMResult<void> result;
    if (resolvedKind == ConversationKind.team ||
        resolvedKind == ConversationKind.superTeam) {
      result = await NimCore.instance.settingsService.setTeamMessageMuteMode(
        target,
        resolvedKind == ConversationKind.superTeam
            ? NIMTeamType.typeSuper
            : NIMTeamType.typeNormal,
        muted
            ? NIMTeamMessageMuteMode.teamMessageMuteModeOn
            : NIMTeamMessageMuteMode.teamMessageMuteModeOff,
      );
    } else {
      result = await NimCore.instance.settingsService.setP2PMessageMuteMode(
        target,
        muted
            ? NIMP2PMessageMuteMode.p2pMessageMuteModeOn
            : NIMP2PMessageMuteMode.p2pMessageMuteModeOff,
      );
    }
    if (!result.isSuccess) {
      throw ConversationException(
        result.code,
        result.errorDetails ?? 'Failed to update the mute state',
      );
    }
  }

  @override
  Future<void> delete(
    String conversationId, {
    required bool clearMessages,
  }) async {
    final result = await _conversationService.deleteConversation(
      conversationId,
      clearMessages,
    );
    if (!result.isSuccess) {
      throw ConversationException(
        result.code,
        result.errorDetails ?? 'Failed to delete the conversation',
      );
    }
  }

  /// Releases all NIM event subscriptions.
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _changes.close();
    await _totalUnread.close();
  }
}
