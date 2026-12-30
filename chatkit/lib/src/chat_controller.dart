// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'conversation_id.dart';
import 'reporting.dart';

/// State rendered by [ChatPage].
class ChatState {
  const ChatState({
    this.messages = const <ChatMessage>[],
    this.loading = false,
    this.loadingMore = false,
    this.hasMore = true,
    this.highlightedMessageId,
    this.error,
  });

  final List<ChatMessage> messages;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final String? highlightedMessageId;
  final String? error;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? loading,
    bool? loadingMore,
    bool? hasMore,
    String? highlightedMessageId,
    String? error,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      hasMore: hasMore ?? this.hasMore,
      highlightedMessageId: highlightedMessageId ?? this.highlightedMessageId,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Loads and mutates one conversation's messages.
class ChatController extends StateNotifier<ChatState> {
  ChatController({
    required ChatMessageRepository repository,
    required this.conversationId,
    PinRepository? pinRepository,
    FavoriteRepository? favoriteRepository,
    ChatTranslationService? translationService,
    ChatSpeechToTextService? speechToTextService,
    ChatReadReceiptRepository? readReceiptRepository,
    ChatCallCapability? callCapability,
    StickerCapability? stickerCapability,
    ChatPushCapability? pushCapability,
    String? currentAccountId,
  })  : _repository = repository,
        _pinRepository = pinRepository,
        _favoriteRepository = favoriteRepository,
        _translationService = translationService,
        _speechToTextService = speechToTextService,
        _readReceiptRepository = readReceiptRepository,
        _callCapability = callCapability,
        _stickerCapability = stickerCapability,
        _pushCapability = pushCapability,
        _currentAccountId = currentAccountId,
        super(const ChatState(loading: true)) {
    reportChatKitInitialized();
    _events = repository.events
        .where((event) => event.conversationId == conversationId)
        .listen(_onEvent);
    _progress = repository.progress.listen(_onProgress);
    _pinChanges = _pinRepository?.detailedChanges.listen((change) {
      if (change.conversationId == null ||
          change.conversationId == conversationId) {
        unawaited(_refreshPinnedFlags());
      }
    });
    unawaited(loadInitial());
  }

  final ChatMessageRepository _repository;
  final PinRepository? _pinRepository;
  final FavoriteRepository? _favoriteRepository;
  final ChatTranslationService? _translationService;
  final ChatSpeechToTextService? _speechToTextService;
  final ChatReadReceiptRepository? _readReceiptRepository;
  final ChatCallCapability? _callCapability;
  final StickerCapability? _stickerCapability;
  final ChatPushCapability? _pushCapability;
  final String? _currentAccountId;
  final String conversationId;
  late final StreamSubscription<ChatMessageEvent> _events;
  late final StreamSubscription<ChatMessageProgress> _progress;
  StreamSubscription<ChatReadReceipt>? _receipts;
  StreamSubscription<ChatP2PReadReceipt>? _p2pReceipts;
  StreamSubscription<PinChange>? _pinChanges;
  final _receiptRequests = <String>{};

  Future<void> loadInitial() async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final page = await _repository.loadHistory(
        conversationId: conversationId,
      );
      state = ChatState(
        messages: page.messages,
        hasMore: page.hasMore,
      );
      unawaited(_refreshPinnedFlags());
      // `loadInitial` also runs on reconnect, so drop the previous listeners
      // before wiring new ones instead of stacking duplicates.
      await _receipts?.cancel();
      await _p2pReceipts?.cancel();
      _receipts = _readReceiptRepository?.changes.listen((receipt) {
        _updateMessage(
          receipt.messageId,
          (message) => message.copyWith(receipt: receipt),
        );
      });
      // Direct chats report one read timestamp per conversation, so a single
      // event marks every older outgoing message as read.
      _p2pReceipts = _readReceiptRepository?.p2pChanges.listen((receipt) {
        if (receipt.conversationId == conversationId) {
          _applyP2PReadTimestamp(receipt.timestamp);
        }
      });
      unawaited(_loadReceipts());
      // The page is open, so tell the senders that everything currently loaded
      // has been read. Without this the peer never sees a read receipt.
      unawaited(_markVisibleRead());
    } catch (error) {
      state = state.copyWith(
        loading: false,
        error: error.toString(),
      );
    }
  }

  Future<void> loadAround(String messageId) async {
    try {
      final target = await _repository.loadMessage(messageId);
      final anchorId = target?.id ?? messageId;
      final page = await _repository.loadHistory(
        conversationId: conversationId,
        anchor: ChatMessageAnchor(messageId: anchorId),
      );
      final messages = <ChatMessage>[
        if (target != null) target,
        ...page.messages,
      ];
      final known = <String>{};
      final unique = <ChatMessage>[];
      for (final message in messages) {
        if (known.add(message.id)) {
          unique.add(message);
        }
      }
      unique.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      state = state.copyWith(
        messages: unique,
        loading: false,
        highlightedMessageId: target?.id ?? messageId,
      );
      unawaited(_loadReceipts());
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.hasMore || state.messages.isEmpty) {
      return;
    }
    state = state.copyWith(loadingMore: true);
    final last = state.messages.last;
    try {
      final page = await _repository.loadMore(
        conversationId: conversationId,
        anchor: ChatMessageAnchor(
          messageId: last.id,
          timestamp: last.timestamp.millisecondsSinceEpoch,
        ),
      );
      final known = state.messages.map((message) => message.id).toSet();
      final merged = [
        ...state.messages,
        ...page.messages.where((message) => !known.contains(message.id)),
      ];
      state = state.copyWith(
        messages: merged,
        loadingMore: false,
        hasMore: page.hasMore,
      );
      unawaited(_loadReceipts());
    } catch (error) {
      state = state.copyWith(
        loadingMore: false,
        error: error.toString(),
      );
    }
  }

  Future<ChatMessage?> sendText(
    String text, {
    List<ChatMessageMention> mentions = const <ChatMessageMention>[],
    ChatReplyInfo? reply,
  }) async {
    final value = text.trim();
    if (value.isEmpty) {
      return null;
    }
    // The composer reports offsets in the raw input; shift them past any
    // leading whitespace that `trim()` removes.
    final leading = text.length - text.trimLeft().length;
    final normalized = ChatMentionCodec.normalize(
      mentions
          .map((mention) => mention.shifted(-leading))
          .toList(growable: false),
      value,
    );
    try {
      final request = await _applyPushCapability(
        ChatSendRequest(
          conversationId: conversationId,
          type: ChatMessageType.text,
          text: value,
          mentions: normalized,
          reply: reply,
        ),
      );
      final message = await _repository.send(request);
      _upsert(message);
      // A freshly sent group message should start with its real 0/N receipt
      // instead of waiting for the first read event.
      unawaited(_refreshReceipt(message.id));
      return message;
    } catch (error) {
      state = state.copyWith(error: error.toString());
      return null;
    }
  }

  Future<void> resend(String messageId) async {
    try {
      await _repository.resend(messageId);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> delete(String messageId) async {
    try {
      await _repository.delete(messageId);
      state = state.copyWith(
        messages: state.messages
            .where((message) => message.id != messageId)
            .toList(growable: false),
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> recall(String messageId) async {
    try {
      await _repository.recall(messageId);
      final updated = [
        for (final message in state.messages)
          if (message.id == messageId)
            message.copyWith(revoked: true, text: null)
          else
            message,
      ];
      state = state.copyWith(messages: updated);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<ChatMessage?> send(ChatSendRequest request) async {
    try {
      final message =
          await _repository.send(await _applyPushCapability(request));
      _upsert(message);
      unawaited(_refreshReceipt(message.id));
      return message;
    } catch (error) {
      state = state.copyWith(error: error.toString());
      return null;
    }
  }

  Future<ChatSendRequest> _applyPushCapability(ChatSendRequest request) async {
    final capability = _pushCapability;
    if (capability == null || request.pushConfig != null) {
      return request;
    }
    try {
      final config = await capability.configFor(request);
      return config == null ? request : request.copyWith(pushConfig: config);
    } catch (_) {
      // Push is optional; a failed push policy must not block message sending.
      return request;
    }
  }

  Future<void> _refreshPinnedFlags() async {
    final repository = _pinRepository;
    if (repository == null || state.messages.isEmpty) {
      return;
    }
    try {
      final pinned = await repository.loadPinnedMessages(conversationId);
      final pinnedBy = <String, String?>{
        for (final message in pinned) message.id: message.pinnedBy,
      };
      var changed = false;
      final messages = <ChatMessage>[];
      for (final message in state.messages) {
        final isPinned = pinnedBy.containsKey(message.id);
        final operatorId = isPinned ? pinnedBy[message.id] : null;
        if (message.pinned != isPinned ||
            (isPinned && message.pinnedBy != operatorId)) {
          changed = true;
          messages.add(
            message.copyWith(
              pinned: isPinned,
              pinnedBy: operatorId,
              clearPinnedBy: !isPinned,
            ),
          );
        } else {
          messages.add(message);
        }
      }
      if (changed) {
        state = state.copyWith(messages: messages);
      }
    } catch (_) {
      // PIN is auxiliary state; keep the message list usable if it cannot refresh.
    }
  }

  Future<void> pin(String messageId) async {
    final repository = _pinRepository;
    if (repository == null) {
      return;
    }
    try {
      await repository.pin(messageId);
      _updateMessage(
        messageId,
        (message) => message.copyWith(
          pinned: true,
          pinnedBy: _currentAccountId,
        ),
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> unpin(String messageId) async {
    final repository = _pinRepository;
    if (repository == null) {
      return;
    }
    try {
      await repository.unpin(messageId);
      _updateMessage(
        messageId,
        (message) => message.copyWith(pinned: false, clearPinnedBy: true),
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> favorite(String messageId) async {
    final repository = _favoriteRepository;
    final message = _find(messageId);
    if (repository == null || message == null) {
      return;
    }
    try {
      await repository.add(message);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> translate(String messageId, String targetLanguage) async {
    final service = _translationService;
    final message = _find(messageId);
    if (service == null || message == null) {
      return;
    }
    try {
      final translated = await service.translate(message, targetLanguage);
      _updateMessage(
        messageId,
        (value) => value.copyWith(translatedText: translated),
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> hideTranslation(String messageId) async {
    _updateMessage(
      messageId,
      (message) => message.copyWith(clearTranslatedText: true),
    );
  }

  Future<void> speechToText(String messageId) async {
    final service = _speechToTextService;
    final message = _find(messageId);
    if (service == null || message == null) {
      return;
    }
    try {
      final text = await service.voiceToText(message);
      _updateMessage(
        messageId,
        (value) => value.copyWith(transcription: text),
      );
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> addReaction(String messageId, String emoji) async {
    try {
      await _repository.addReaction(messageId, emoji);
      _updateMessage(messageId, (message) {
        final reactions = [...message.reactions];
        final index = reactions.indexWhere((item) => item.emoji == emoji);
        if (index >= 0) {
          final item = reactions[index];
          // A pushed notification for this account may already have applied
          // the reaction. Skip the optimistic update in that case so the
          // count is not incremented twice.
          if (item.reactedByMe) {
            return message;
          }
          reactions[index] = ChatReaction(
            emoji: emoji,
            count: item.count + 1,
            reactedByMe: true,
          );
        } else {
          reactions.add(
            ChatReaction(emoji: emoji, count: 1, reactedByMe: true),
          );
        }
        return message.copyWith(reactions: reactions);
      });
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> forwardMessages(
    List<String> messageIds,
    List<String> targetConversationIds, {
    bool merge = false,
  }) async {
    try {
      for (final target in targetConversationIds) {
        await _repository.forwardMessages(
          messageIds,
          target,
          merge: merge,
        );
      }
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> forwardText(
    String text,
    List<String> targetConversationIds,
  ) async {
    for (final target in targetConversationIds) {
      try {
        await _repository.send(
          ChatSendRequest(
            conversationId: target,
            type: ChatMessageType.text,
            text: text,
          ),
        );
      } catch (error) {
        state = state.copyWith(error: error.toString());
      }
    }
  }

  Future<void> startCall({required bool video}) async {
    final capability = _callCapability;
    if (capability == null || !capability.isAvailable) {
      state = state.copyWith(error: 'Call is not available');
      return;
    }
    try {
      if (video) {
        await capability.startVideoCall(conversationId);
      } else {
        await capability.startVoiceCall(conversationId);
      }
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  Future<void> sendSticker(Sticker sticker) async {
    final capability = _stickerCapability;
    if (capability == null || !capability.isAvailable) {
      state = state.copyWith(error: 'Sticker is not available');
      return;
    }
    try {
      await capability.sendSticker(conversationId, sticker);
    } catch (error) {
      state = state.copyWith(error: error.toString());
    }
  }

  ChatMessage? _find(String messageId) {
    for (final message in state.messages) {
      if (message.id == messageId) {
        return message;
      }
    }
    return null;
  }

  void _updateMessage(
    String messageId,
    ChatMessage Function(ChatMessage message) update,
  ) {
    state = state.copyWith(
      messages: [
        for (final message in state.messages)
          if (message.id == messageId) update(message) else message,
      ],
    );
  }

  void clearError() => state = state.copyWith(clearError: true);

  Future<void> _loadReceipts() async {
    final repository = _readReceiptRepository;
    if (repository == null) {
      return;
    }
    if (!conversationIsTeam(conversationId, null)) {
      try {
        final timestamp = await repository.p2pReadTimestamp(conversationId);
        if (timestamp != null) {
          _applyP2PReadTimestamp(timestamp);
        }
      } catch (_) {
        // Read receipts are best-effort; message content stays available.
      }
      return;
    }
    // Fetch every own message that still lacks a receipt. Older pages that
    // arrive through `loadMore`/`loadAround` also get their real receipt
    // instead of keeping the empty "unread" ring forever.
    final outgoing = state.messages
        .where(
          (message) =>
              message.isOutgoing &&
              !message.revoked &&
              message.readReceiptEnabled &&
              (message.receipt == null || message.receipt!.totalCount <= 0) &&
              _receiptRequests.add(message.id),
        )
        .toList(growable: false);
    for (final message in outgoing) {
      try {
        final receipt = await repository.teamReceipt(message.id);
        _updateMessage(
          message.id,
          (value) => value.copyWith(receipt: receipt),
        );
      } catch (_) {
        // Read receipts are best-effort; message content stays available.
      } finally {
        _receiptRequests.remove(message.id);
      }
    }
  }

  /// Reports the currently loaded incoming messages as read.
  Future<void> _markVisibleRead() async {
    final repository = _readReceiptRepository;
    if (repository == null) {
      return;
    }
    final incoming = state.messages
        .where((message) => !message.isOutgoing && !message.revoked)
        .toList(growable: false);
    if (incoming.isEmpty) {
      return;
    }
    try {
      if (conversationIsTeam(conversationId, null)) {
        await repository.markTeamRead(
          incoming.map((message) => message.id).toList(growable: false),
        );
      } else {
        // One direct-chat receipt marks every older message read as well.
        await repository.markP2PRead(incoming.first.id);
      }
    } catch (_) {
      // Opening the page must not fail because a receipt could not be sent.
    }
  }

  /// Reports a newly received message as read while the page is open.
  Future<void> _markReceivedRead(ChatMessage message) async {
    if (message.isOutgoing || message.revoked) {
      return;
    }
    final repository = _readReceiptRepository;
    if (repository == null) {
      return;
    }
    try {
      if (conversationIsTeam(conversationId, null)) {
        await repository.markTeamRead([message.id]);
      } else {
        await repository.markP2PRead(message.id);
      }
    } catch (_) {
      // Best effort.
    }
  }

  /// Refreshes one group message receipt after it is sent.
  Future<void> _refreshReceipt(String messageId) async {
    final repository = _readReceiptRepository;
    if (repository == null || !conversationIsTeam(conversationId, null)) {
      return;
    }
    final current = _find(messageId);
    if (current != null && !current.readReceiptEnabled) {
      return;
    }
    try {
      final receipt = await repository.teamReceipt(messageId);
      // An empty result usually means the server has not produced the
      // receipt yet. Keep the message pending instead of caching 0/0.
      if (receipt.totalCount > 0) {
        _updateMessage(
            messageId, (message) => message.copyWith(receipt: receipt));
        return;
      }
    } catch (_) {
      // Best effort; the receipt event stream still updates the mark later.
    }
    // Some backends return an empty summary right after sending while the
    // detailed API already knows the counts. Fall back to it so the newly
    // sent bubble shows "0/N" and stays tappable.
    if (repository is ChatTeamMessageReceiptDetailRepository) {
      try {
        final detail =
            await (repository as ChatTeamMessageReceiptDetailRepository)
                .teamReceiptDetail(messageId);
        final total = detail.readCount + detail.unreadCount;
        if (total > 0) {
          _updateMessage(
            messageId,
            (message) => message.copyWith(
              receipt: ChatReadReceipt(
                messageId: messageId,
                readCount: detail.readCount,
                totalCount: total,
              ),
            ),
          );
        }
      } catch (_) {
        // Still best effort; the event stream can update it later.
      }
    }
  }

  /// Loads the read/unread member lists of one group message and refreshes
  /// the bubble's read count at the same time.
  Future<ChatTeamMessageReceiptDetail?> loadTeamReceiptDetail(
    String messageId,
  ) async {
    final repository = _readReceiptRepository;
    if (repository is! ChatTeamMessageReceiptDetailRepository) {
      return null;
    }
    try {
      final detail =
          await (repository as ChatTeamMessageReceiptDetailRepository)
              .teamReceiptDetail(messageId);
      if (detail.readCount + detail.unreadCount > 0) {
        _updateMessage(
          messageId,
          (message) => message.copyWith(
            receipt: ChatReadReceipt(
              messageId: messageId,
              readCount: detail.readCount,
              totalCount: detail.readCount + detail.unreadCount,
            ),
          ),
        );
      }
      return detail;
    } catch (_) {
      return null;
    }
  }

  /// Marks every outgoing message at or before [timestamp] as read.
  void _applyP2PReadTimestamp(int timestamp) {
    var changed = false;
    final updated = <ChatMessage>[];
    for (final message in state.messages) {
      final read = message.isOutgoing &&
          !message.revoked &&
          message.timestamp.millisecondsSinceEpoch <= timestamp;
      final alreadyMarked = (message.receipt?.readCount ?? 0) > 0;
      if (read && !alreadyMarked) {
        changed = true;
        updated.add(
          message.copyWith(
            receipt: ChatReadReceipt(
              messageId: message.id,
              readCount: 1,
              totalCount: 1,
            ),
          ),
        );
      } else {
        updated.add(message);
      }
    }
    if (changed) {
      state = state.copyWith(messages: updated);
    }
  }

  void _onEvent(ChatMessageEvent event) {
    switch (event) {
      case ChatMessageReceived(:final message):
        _upsert(message);
        unawaited(_markReceivedRead(message));
      case ChatMessageUpdated(:final message):
        _upsert(message);
      case ChatMessageDeleted(:final messageId):
        state = state.copyWith(
          messages: state.messages
              .where((message) => message.id != messageId)
              .toList(growable: false),
        );
      case ChatMessageRevoked(:final messageId):
        state = state.copyWith(
          messages: [
            for (final message in state.messages)
              if (message.id == messageId)
                message.copyWith(revoked: true, text: null)
              else
                message,
          ],
        );
      case ChatMessageReactionChanged(
          :final messageId,
          :final serverMessageId,
          :final emoji,
          :final operatorId,
          :final added,
        ):
        _applyReactionChange(
          messageId: messageId,
          serverMessageId: serverMessageId,
          emoji: emoji,
          operatorId: operatorId,
          added: added,
        );
    }
  }

  /// Applies a reaction operation pushed by the server.
  ///
  /// Only messages that are already loaded are touched: a reaction on a
  /// message outside the visible page must not inject that message into the
  /// list.
  void _applyReactionChange({
    required String? messageId,
    required String? serverMessageId,
    required String emoji,
    required String operatorId,
    required bool added,
  }) {
    ChatMessage? target;
    for (final message in state.messages) {
      if ((messageId != null && message.id == messageId) ||
          (serverMessageId != null && message.id == serverMessageId)) {
        target = message;
        break;
      }
    }
    if (target == null) {
      return;
    }
    final mine = _currentAccountId != null && operatorId == _currentAccountId;
    final reactions = [...target.reactions];
    final index = reactions.indexWhere((item) => item.emoji == emoji);
    if (added) {
      if (index >= 0) {
        final item = reactions[index];
        // The account's own add is already applied optimistically, and a
        // duplicate push must not increment the count again.
        if (mine && item.reactedByMe) {
          return;
        }
        reactions[index] = ChatReaction(
          emoji: emoji,
          count: item.count + 1,
          reactedByMe: item.reactedByMe || mine,
        );
      } else {
        reactions.add(ChatReaction(emoji: emoji, count: 1, reactedByMe: mine));
      }
    } else {
      if (index < 0) {
        return;
      }
      final item = reactions[index];
      // A removal from this account that the state never counted as "mine"
      // is a duplicate push or stale state; do not subtract someone else's.
      if (mine && !item.reactedByMe) {
        return;
      }
      final count = item.count - 1;
      if (count <= 0) {
        reactions.removeAt(index);
      } else {
        reactions[index] = ChatReaction(
          emoji: emoji,
          count: count,
          reactedByMe: mine ? false : item.reactedByMe,
        );
      }
    }
    _updateMessage(
      target.id,
      (message) => message.copyWith(reactions: reactions),
    );
  }

  void _onProgress(ChatMessageProgress progress) {
    state = state.copyWith(
      messages: [
        for (final message in state.messages)
          if (message.id == progress.messageId && message.attachment != null)
            message.copyWith(
              attachment: message.attachment!.copyWith(
                progress: progress.progress,
                status: progress.status,
              ),
            )
          else
            message,
      ],
    );
  }

  void _upsert(ChatMessage message) {
    final messages = [...state.messages];
    final index = messages.indexWhere((item) => item.id == message.id);
    if (index >= 0) {
      messages[index] = message;
    } else {
      messages.add(message);
    }
    messages.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    state = state.copyWith(messages: messages, loading: false);
  }

  @override
  void dispose() {
    unawaited(_events.cancel());
    unawaited(_progress.cancel());
    unawaited(_receipts?.cancel() ?? Future<void>.value());
    unawaited(_p2pReceipts?.cancel() ?? Future<void>.value());
    unawaited(_pinChanges?.cancel() ?? Future<void>.value());
    super.dispose();
  }
}

final chatControllerProvider =
    StateNotifierProvider.autoDispose.family<ChatController, ChatState, String>(
  (ref, conversationId) {
    final controller = ChatController(
      repository: ref.watch(chatMessageRepositoryProvider),
      conversationId: conversationId,
      pinRepository: ref.watch(pinRepositoryProvider),
      favoriteRepository: ref.watch(favoriteRepositoryProvider),
      translationService: ref.watch(chatTranslationServiceProvider),
      speechToTextService: ref.watch(chatSpeechToTextServiceProvider),
      readReceiptRepository: ref.watch(chatReadReceiptRepositoryProvider),
      callCapability: ref.watch(chatCallCapabilityProvider),
      stickerCapability: ref.watch(stickerCapabilityProvider),
      pushCapability: ref.watch(chatPushCapabilityProvider),
      currentAccountId: ref.watch(currentAccountIdProvider),
    );
    return controller;
  },
);
