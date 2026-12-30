// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:just_audio/just_audio.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'audio_glyph.dart';
import 'audio_waveform.dart';
import 'avatar.dart';
import 'chat_controller.dart';
import 'chat_media_capability.dart';
import 'chat_notification.dart';
import 'chat_read_status.dart';
import 'chat_reply_preview.dart';
import 'chat_sender_identity.dart';
import 'chat_selector.dart';
import 'chat_time.dart';
import 'conversation_id.dart';
import 'figma_circle_button.dart';
import 'glass_bar.dart';
import 'chat_theme.dart';
import 'mention_input_controller.dart';
import 'mention_picker.dart';
import 'merged_forward.dart';
import 'chat_selection.dart';
import 'message_actions.dart';
import 'reaction_emoji.dart';
import 'reactions_bar.dart';
import 'recording_bar.dart';

part 'chat_page.composer.dart';
part 'chat_page.message.dart';
part 'chat_page.chrome.dart';
part 'chat_page.forward.dart';

/// The chat page for one conversation.
class ChatPage extends ConsumerStatefulWidget {
  const ChatPage({
    super.key,
    required this.conversationId,
    this.conversationType,
    this.initialMessageId,
  });

  final String conversationId;
  final String? conversationType;
  final String? initialMessageId;

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final _inputController = MentionTextEditingController();
  final _scrollController = ScrollController();
  ChatMessage? _replyTo;
  ChatVoiceRecorder? _recorder;
  bool _recording = false;
  final _recordingLevels = <double>[];
  int _recordingElapsedMs = 0;
  Timer? _recordingTicker;
  StreamSubscription<double>? _amplitudeSub;

  /// Figma: a voice message is between one second and one minute.
  static const _minVoiceMs = 1000;
  static const _maxVoiceMs = 60000;
  bool _cancelRecording = false;
  DateTime? _recordingStarted;
  final _selected = <String>{};
  final _messageKeys = <String, GlobalKey>{};
  String _lastComposerText = '';
  bool _mentionPickerOpen = false;
  Timer? _typingTimer;
  Timer? _draftTimer;
  ChatDraftStore? _draftStore;
  Stream<bool>? _typingStream;
  Future<_ChatHeaderData>? _titleFuture;

  /// Same string the navigation bar shows, reused by the reply quote.
  String? _resolvedTitle;
  final _inputFocus = FocusNode();
  bool _emojiVisible = false;
  bool _moreVisible = false;
  StreamSubscription<void>? _titleChanges;
  ConversationRepository? _conversations;

  @override
  void initState() {
    super.initState();
    try {
      _conversations = ref.read(conversationRepositoryProvider);
    } catch (_) {
      // The chat still has to open when conversation state is unavailable.
      _conversations = null;
    }
    unawaited(_enterConversation());
    _draftStore = ref.read(chatDraftStoreProvider);
    unawaited(_restoreDraft());
    _titleFuture = _loadTitle();
    if (widget.initialMessageId?.isNotEmpty == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_loadInitialMessage());
      });
    }
    final isTeamConversation = conversationIsTeam(
      widget.conversationId,
      widget.conversationType,
    );
    final titleChanges = isTeamConversation
        ? ref.read(teamRepositoryProvider).changes
        : ref.read(friendRepositoryProvider).changes;
    _titleChanges = titleChanges.listen((_) {
      if (!mounted) return;
      if (isTeamConversation) {
        final teamId = conversationTargetId(widget.conversationId);
        // The owner can toggle the group mute from the group settings page;
        // refresh the mute state and the notification group kind when the
        // team info changes.
        ref.invalidate(teamSettingsProvider(teamId));
        ref.invalidate(chatMutedProvider(teamId));
      }
      setState(() => _titleFuture = _loadTitle());
    });
    _inputFocus.addListener(_onInputFocusChanged);
    if (widget.conversationType == 'p2p') {
      _typingStream =
          ref.read(chatTypingServiceProvider).typingFor(widget.conversationId);
    }
    // The composer listens for every conversation: a group needs the "@"
    // trigger and all conversations persist a draft.
    _inputController.addListener(_onInputChanged);
  }

  Future<void> _loadInitialMessage() async {
    final messageId = widget.initialMessageId;
    if (messageId == null || messageId.isEmpty || !mounted) {
      return;
    }
    final controller =
        ref.read(chatControllerProvider(widget.conversationId).notifier);
    // The provider starts its initial page load in the controller constructor.
    // Wait briefly for that load before replacing it with the anchor page.
    for (var i = 0;
        i < 80 &&
            ref.read(chatControllerProvider(widget.conversationId)).loading;
        i++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
    if (!mounted) return;
    await controller.loadAround(messageId);
    if (!mounted) return;
    _scrollToMessage(
      ref
              .read(chatControllerProvider(widget.conversationId))
              .highlightedMessageId ??
          messageId,
    );
  }

  GlobalKey _messageKey(String messageId) {
    return _messageKeys.putIfAbsent(messageId, GlobalKey.new);
  }

  void _scrollToMessage(String messageId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = _messageKeys[messageId]?.currentContext;
      if (targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: .5,
      );
    });
  }

  /// Brings the reversed list back to the newest message at its bottom edge.
  ///
  /// Offset zero is the newest message for a reversed list, so after sending
  /// while the user is reading history the list scrolls back down.
  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (_scrollController.position.pixels <= 0) return;
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  /// Clears the unread badge and marks this conversation as the one being
  /// read, matching the domestic chat entry flow.
  Future<void> _enterConversation() async {
    try {
      await _conversations?.enterConversation(widget.conversationId);
    } catch (_) {
      // Best-effort: the message list must still work if NIM rejects the call.
    }
  }

  /// Clears messages that arrived while the page was open and releases the
  /// active conversation so the next entry starts from a clean state.
  Future<void> _leaveConversation() async {
    try {
      await _conversations?.leaveConversation(widget.conversationId);
    } catch (_) {
      // Best-effort; the list reloads from NIM on the next event anyway.
    }
  }

  @override
  void dispose() {
    unawaited(_leaveConversation());
    _typingTimer?.cancel();
    _draftTimer?.cancel();
    _titleChanges?.cancel();
    _inputController.removeListener(_onInputChanged);
    _inputFocus.removeListener(_onInputFocusChanged);
    _inputFocus.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    _amplitudeSub?.cancel();
    _recordingTicker?.cancel();
    unawaited(_recorder?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final state = ref.watch(chatControllerProvider(widget.conversationId));
    final selectionMode = _selected.isNotEmpty;
    final controller =
        ref.read(chatControllerProvider(widget.conversationId).notifier);
    ref.listen<bool>(connectionStatusProvider, (previous, next) {
      if (previous == false && next) {
        controller.loadInitial();
      }
    });
    ref.listen(chatControllerProvider(widget.conversationId), (previous, next) {
      final error = next.error;
      if (error != null && error != previous?.error) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(error)));
        controller.clearError();
      }
    });
    final media = MediaQuery.of(context);
    final callCapability = ref.watch(chatCallCapabilityProvider);
    final isTeam = conversationIsTeam(
      widget.conversationId,
      widget.conversationType,
    );
    final teamId = isTeam ? conversationTargetId(widget.conversationId) : null;
    var muted = false;
    if (teamId != null) {
      ref.listen<AsyncValue<bool>>(chatMutedProvider(teamId), (previous, next) {
        final wasMuted = previous?.valueOrNull ?? false;
        final nowMuted = next.valueOrNull ?? false;
        if (nowMuted && !wasMuted) {
          _clearForMute();
        }
      });
      muted = ref.watch(chatMutedProvider(teamId)).valueOrNull ?? false;
    }
    // Space the floating bars occupy; the list scrolls underneath them.
    final topInset = media.padding.top + ChatTheme.headerHeight;
    final safeBottom = media.padding.bottom;
    final panelHeight = !muted && _emojiVisible
        ? 288.0 + 56.0 + safeBottom
        : !muted && _moreVisible
            ? _MorePanel.heightFor(safeBottom)
            : 0.0;
    final bottomInset = selectionMode
        ? ChatTheme.selectionBarHeight(safeBottom)
        : ChatTheme.composerHeight +
            ChatTheme.composerBottomGap +
            (_emojiVisible || _moreVisible ? 0 : safeBottom) +
            panelHeight +
            (_replyTo != null
                ? _replyBarHeight(context) + ChatTheme.replyBarGap
                : 0);
    final replyBar = !selectionMode && _replyTo != null
        ? _ReplyBar(
            message: _replyTo!,
            // A direct chat reuses the navigation-bar name; a group keeps the
            // actual sender.
            peerTitle: conversationIsTeam(
              widget.conversationId,
              widget.conversationType,
            )
                ? null
                : _resolvedTitle,
            onCancel: () => setState(() => _replyTo = null),
          )
        : null;
    return Scaffold(
      backgroundColor: ChatTheme.background,
      // The list scrolls under the glass header, otherwise the blur has no
      // backdrop and the bar reads as flat white.
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        toolbarHeight: 60,
        // Figma: 16pt edge inset + 44pt button + 12pt gap before the avatar.
        automaticallyImplyLeading: false,
        leadingWidth: selectionMode ? 0 : 16 + 44 + 12,
        titleSpacing: selectionMode ? 16 : 0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        // The transparent bar sits on the light glass header, so the status bar
        // icons must follow the chat theme instead of the transparent color.
        systemOverlayStyle: UIKitSystemUi.current,
        flexibleSpace: GlassBar(
          colors: [
            ChatTheme.background,
            ChatTheme.background.withValues(alpha: .8),
            ChatTheme.background.withValues(alpha: 0),
          ],
          stops: _headerGlassStops(
            MediaQuery.paddingOf(context).top,
            ChatTheme.headerHeight,
          ),
          sigma: ChatTheme.barBlurSigma,
        ),
        leading: selectionMode
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FigmaCircleButton(
                    key: const ValueKey('chat-header-back'),
                    asset: 'chat_back.svg',
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        Navigator.of(context).maybePop();
                      }
                    },
                  ),
                ),
              ),
        title: selectionMode
            ? _SelectionHeader(
                title: localizations.selectedCount(_selected.length),
                onBack: () => setState(_selected.clear),
              )
            : FutureBuilder<_ChatHeaderData>(
                future: _titleFuture,
                builder: (context, snapshot) {
                  // While the profile loads, the id keeps the header meaningful.
                  final header = snapshot.data ??
                      _ChatHeaderData(
                        conversationTargetId(widget.conversationId),
                        null,
                      );
                  final memberCount = header.memberCount;
                  final subtitle = memberCount != null && memberCount > 0
                      ? localizations.groupMembers(memberCount)
                      : null;
                  final label = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ChatAvatar(
                        title: header.avatarLabel,
                        avatarUrl: header.avatarUrl,
                        size: 40,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              header.title,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                height: 20 / 15,
                                fontWeight: FontWeight.w600,
                                color: ChatTheme.incomingText,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 16 / 12,
                                  color: ChatTheme.headerSubtitle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                  final tappableLabel = isTeam
                      ? label
                      : GestureDetector(
                          key: const ValueKey('chat-header-profile'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => context.pushNamed(
                            UIKitRouteNames.contactProfile,
                            queryParameters: {
                              UIKitRouteParams.accountId:
                                  conversationTargetId(widget.conversationId),
                            },
                          ),
                          child: label,
                        );
                  if (widget.conversationType != 'p2p' ||
                      _typingStream == null) {
                    return tappableLabel;
                  }
                  return StreamBuilder<bool>(
                    stream: _typingStream,
                    builder: (context, typing) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          tappableLabel,
                          if (typing.data == true)
                            Padding(
                              padding: const EdgeInsets.only(left: 48),
                              child: Text(
                                'typing...',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: ChatTheme.secondaryText,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  );
                },
              ),
        actions: [
          if (!selectionMode)
            _headerAction(
              isTeam: isTeam,
              callCapability: callCapability,
              controller: controller,
            ),
        ],
      ),
      body: Stack(
        children: [
          // The message list runs underneath both glass bars, which is
          // what gives the backdrop blur something to sample.
          Positioned.fill(
            child: state.loading
                ? const Center(child: CircularProgressIndicator())
                : state.messages.isEmpty
                    ? _EmptyState(localizations: localizations)
                    : NotificationListener<ScrollNotification>(
                        onNotification: (notification) {
                          if (notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 80) {
                            controller.loadMore();
                          }
                          return false;
                        },
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ListView.builder(
                            controller: _scrollController,
                            reverse: true,
                            // A short conversation stays anchored at the top
                            // of the viewport; the remaining blank space sits
                            // below the last message instead of above the
                            // first one.
                            shrinkWrap: true,
                            // Padding is physical even for a reversed list: the
                            // header inset stays on top and the composer/panel
                            // inset goes to the bottom so opening the more panel
                            // pushes the messages up like the keyboard.
                            padding: EdgeInsets.only(
                              left: ChatTheme.horizontalPadding,
                              right: ChatTheme.horizontalPadding,
                              top: topInset + 12,
                              bottom: bottomInset + 12,
                            ),
                            itemCount:
                                state.messages.length + (state.hasMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index >= state.messages.length) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final message = state.messages[index];
                              // The list is reversed, so `older` is the message
                              // rendered above this one.
                              final older = index + 1 < state.messages.length
                                  ? state.messages[index + 1]
                                  : null;
                              // Domestic `showTimeInterval` default: a timestamp
                              // is inserted when the gap to the message above is
                              // strictly longer than five minutes.
                              final showTime = older == null ||
                                  message.timestamp
                                          .difference(older.timestamp)
                                          .inMilliseconds >
                                      chatTimeSeparatorGap.inMilliseconds;
                              // Consecutive normal messages from the same
                              // sender share one avatar and one nickname. System
                              // lines (tips / notifications) are not part of a
                              // sender run, so they neither consume the run's
                              // first avatar nor hide the next normal message.
                              final continuesRun = !_isSystemMessage(message) &&
                                  older != null &&
                                  !_isSystemMessage(older) &&
                                  !showTime &&
                                  older.senderId == message.senderId &&
                                  older.direction == message.direction;
                              return Column(
                                children: [
                                  if (showTime)
                                    _TimeSeparator(time: message.timestamp),
                                  _MessageRow(
                                    key: _messageKey(message.id),
                                    message: message,
                                    conversationType: widget.conversationType,
                                    showSender: !continuesRun,
                                    selectionMode: selectionMode,
                                    selected: _selected.contains(message.id),
                                    highlighted: state.highlightedMessageId ==
                                        message.id,
                                    onSelect: () =>
                                        _toggleSelection(message.id),
                                    onLongPress: (_) => selectionMode
                                        ? _toggleSelection(message.id)
                                        : _showMessageMenu(message, controller),
                                    onReact: (emoji) => controller.addReaction(
                                        message.id, emoji),
                                    onReactPicker: () => _showReactionPicker(
                                      message,
                                      controller,
                                    ),
                                    onRetry: message.status ==
                                            ChatMessageStatus.failed
                                        ? () => controller.resend(message.id)
                                        : null,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!selectionMode && _recording)
                  RecordingBar(
                    elapsedMs: _recordingElapsedMs,
                    levels: _recordingLevels,
                    cancelling: _cancelRecording,
                    onCancel: () => _finishRecording(cancel: true),
                    onSend: () => _finishRecording(cancel: false),
                    safeBottom: MediaQuery.paddingOf(context).bottom,
                    replyBar: replyBar,
                  ),
                if (!selectionMode && !_recording)
                  _Composer(
                    safeBottom: _emojiVisible || _moreVisible
                        ? 0
                        : MediaQuery.paddingOf(context).bottom,
                    focusNode: _inputFocus,
                    controller: _inputController,
                    onSend: _send,
                    onMore: _toggleMore,
                    onCamera: _showCameraOptions,
                    onVoiceStart: _startRecording,
                    onVoiceEnd: () => _finishRecording(cancel: false),
                    onVoiceTap: _toggleRecording,
                    onVoiceMove: _onVoiceMove,
                    recording: _recording,
                    cancelRecording: _cancelRecording,
                    onEmoji: _showEmoji,
                    hint: muted
                        ? localizations.chatMutedHint
                        : localizations.messageHint,
                    muted: muted,
                    moreOpen: _moreVisible,
                    replyBar: replyBar,
                  ),
                if (!selectionMode && !muted && _emojiVisible)
                  _EmojiPanel(
                    onSelected: _insertText,
                    onBackspace: _backspace,
                    onClose: _closeEmoji,
                    safeBottom: MediaQuery.paddingOf(context).bottom,
                  ),
                if (!selectionMode && !muted && _moreVisible)
                  _MorePanel(
                    safeBottom: MediaQuery.paddingOf(context).bottom,
                    onAlbum: () {
                      setState(() => _moreVisible = false);
                      _pickAlbumMedia();
                    },
                    onFile: () {
                      setState(() => _moreVisible = false);
                      _pickFile();
                    },
                  ),
                if (selectionMode)
                  _SelectionToolbar(
                    bottomPadding:
                        safeBottom > ChatTheme.selectionBarBottomPadding
                            ? safeBottom
                            : ChatTheme.selectionBarBottomPadding,
                    deleteEnabled: _selectedMessages().any(_canDeleteMessage),
                    onMergeForward: _mergeForwardSelected,
                    onForwardOneByOne: _forwardSelectedOneByOne,
                    onDelete: _deleteSelected,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Emoji picker used by the "+" chip under a bubble.
  ///
  /// The Figma long-press surface will host the same palette; until it is
  /// rebuilt this sheet is the only entry point.
  Future<void> _showReactionPicker(
    ChatMessage message,
    ChatController controller,
  ) async {
    await showReactionPanel(
      context,
      outgoing: message.isOutgoing,
      messagePreview: _messagePreview(message),
      onReact: (emoji) => controller.addReaction(message.id, emoji),
    );
  }

  /// The Figma long-press surface: quick reactions above the message and the
  /// action card below it.
  /// The message as it should appear inside an overlay: the bubble plus the
  /// reaction chips it already has, so long-press and the reaction panel show
  /// the same thing as the list.
  Widget _messagePreview(ChatMessage message) {
    final outgoing = message.isOutgoing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          outgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        _Bubble(
          message: message,
          conversationType: widget.conversationType,
        ),
        if (!message.revoked && message.reactions.isNotEmpty)
          Transform.translate(
            offset: const Offset(0, -8),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(top: 4),
              child: ReactionsBar(
                reactions: message.reactions,
                outgoing: outgoing,
                onAdd: () {},
                onToggle: (_) {},
              ),
            ),
          ),
      ],
    );
  }

  Future<bool> _confirmDeleteMessage(int count) async {
    if (!mounted) return false;
    final localizations = ChatKitLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(localizations.confirmDeleteMessages(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              localizations.confirm,
              style: TextStyle(color: ChatTheme.danger),
            ),
          ),
        ],
      ),
    );
    return confirmed == true && mounted;
  }

  bool _canDeleteMessage(ChatMessage message) {
    return ChatSelectionRules.canDelete(message);
  }

  bool _isSettledMessage(ChatMessage message) {
    return !message.revoked &&
        message.status != ChatMessageStatus.sending &&
        message.status != ChatMessageStatus.failed;
  }

  bool _canReplyToMessage(ChatMessage message) {
    return _isSettledMessage(message) &&
        message.type != ChatMessageType.notification &&
        message.type != ChatMessageType.tip &&
        message.type != ChatMessageType.call;
  }

  bool _canForwardMessage(ChatMessage message) {
    return _isSettledMessage(message) &&
        message.type != ChatMessageType.audio &&
        message.type != ChatMessageType.call &&
        message.type != ChatMessageType.notification &&
        message.type != ChatMessageType.tip;
  }

  bool _canPinMessage(ChatMessage message) {
    return _isSettledMessage(message) && message.type != ChatMessageType.call;
  }

  bool _canFavoriteMessage(ChatMessage message) {
    return _isSettledMessage(message) &&
        message.type != ChatMessageType.notification &&
        message.type != ChatMessageType.tip &&
        message.type != ChatMessageType.call;
  }

  bool _canSelectMessage(ChatMessage message) {
    return !message.revoked &&
        message.status != ChatMessageStatus.sending &&
        message.type != ChatMessageType.notification &&
        message.type != ChatMessageType.tip;
  }

  Future<void> _deleteMessage(
    ChatMessage message,
    ChatController controller,
  ) async {
    if (!_canDeleteMessage(message)) return;
    if (!await _confirmDeleteMessage(1)) return;
    await controller.delete(message.id);
  }

  Future<void> _showMessageMenu(
    ChatMessage message,
    ChatController controller,
  ) async {
    final localizations = ChatKitLocalizations.of(context)!;
    final items = <MessageActionItem>[
      if (_canReplyToMessage(message))
        MessageActionItem(
          iconAsset: 'act_reply.svg',
          label: localizations.reply,
          onSelected: () => setState(() => _replyTo = message),
        ),
      if (_canForwardMessage(message))
        MessageActionItem(
          iconAsset: 'act_forward.svg',
          label: localizations.forward,
          onSelected: () => _forwardMessage(message),
        ),
      if (_canDeleteMessage(message))
        MessageActionItem(
          iconAsset: 'act_delete.svg',
          label: localizations.delete,
          onSelected: () => _deleteMessage(message, controller),
        ),
      if (message.isOutgoing && _isSettledMessage(message))
        MessageActionItem(
          iconAsset: 'act_unsend.svg',
          label: localizations.recall,
          onSelected: () => controller.recall(message.id),
        ),
    ];
    // Figma's "More" card holds exactly these four entries.
    final moreItems = <MessageActionItem>[
      if (_isSettledMessage(message) && message.type == ChatMessageType.text)
        MessageActionItem(
          iconAsset: 'act_copy.svg',
          label: localizations.copy,
          onSelected: () => Clipboard.setData(
            ClipboardData(text: message.text ?? ''),
          ),
        ),
      if (_canPinMessage(message))
        MessageActionItem(
          iconAsset: 'act_mark.svg',
          label: message.pinned ? localizations.unpin : localizations.pin,
          onSelected: () => message.pinned
              ? controller.unpin(message.id)
              : controller.pin(message.id),
        ),
      if (_canSelectMessage(message))
        MessageActionItem(
          iconAsset: 'act_select.svg',
          label: localizations.select,
          onSelected: () => _toggleSelection(message.id),
        ),
      if (_canFavoriteMessage(message))
        MessageActionItem(
          iconAsset: 'act_favorite.svg',
          label: localizations.favorite,
          onSelected: () => controller.favorite(message.id),
        ),
    ];
    await showMessageActions(
      context,
      outgoing: message.isOutgoing,
      // The message is re-rendered inside the overlay so the reaction bar and
      // the action card always fit around it.
      messagePreview: _messagePreview(message),
      items: items,
      moreItems: moreItems,
      moreLabel: localizations.more,
      onReact: (emoji) => controller.addReaction(message.id, emoji),
    );
  }

  /// The single trailing header action: group settings for teams, call entries
  /// for direct chats when the host injected a call capability.
  Widget _headerAction({
    required bool isTeam,
    required ChatCallCapability? callCapability,
    required ChatController controller,
  }) {
    if (isTeam) {
      return Padding(
        padding: const EdgeInsets.only(right: 16),
        child: FigmaCircleButton(
          key: const ValueKey('chat-header-more'),
          asset: 'chat_more.svg',
          onPressed: _openChatSettings,
        ),
      );
    }
    if (callCapability == null || !callCapability.isAvailable) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FigmaCircleButton(
            key: const ValueKey('chat-header-audio-call'),
            asset: 'chat_call_audio.svg',
            onPressed: () => controller.startCall(video: false),
          ),
          const SizedBox(width: 12),
          FigmaCircleButton(
            key: const ValueKey('chat-header-video-call'),
            asset: 'chat_call_video.svg',
            onPressed: () => controller.startCall(video: true),
          ),
        ],
      ),
    );
  }

  /// Opens the group settings page. Direct chats no longer have a settings
  /// entry; their header only carries the profile and call actions.
  Future<void> _openChatSettings() async {
    final messageId = await context.pushNamed<String>(
      UIKitRouteNames.chatSettings,
      queryParameters: {
        UIKitRouteParams.conversationId: widget.conversationId,
        if (widget.conversationType != null)
          UIKitRouteParams.conversationType: widget.conversationType!,
      },
    );
    if (messageId == null || !mounted) {
      return;
    }
    await ref
        .read(chatControllerProvider(widget.conversationId).notifier)
        .loadAround(messageId);
    if (!mounted) return;
    _scrollToMessage(
      ref
              .read(chatControllerProvider(widget.conversationId))
              .highlightedMessageId ??
          messageId,
    );
  }

  // ignore: unused_element
  void _showChatMenu() {
    final localizations = ChatKitLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.push_pin_outlined),
                title: Text(localizations.pinnedMessages),
                onTap: () {
                  Navigator.of(context).pop();
                  this.context.pushNamed(
                    UIKitRouteNames.chatPin,
                    queryParameters: {
                      UIKitRouteParams.conversationId: widget.conversationId,
                    },
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.star_border),
                title: Text(localizations.favorites),
                onTap: () {
                  Navigator.of(context).pop();
                  this.context.pushNamed(UIKitRouteNames.chatFavorites);
                },
              ),
              ListTile(
                leading: const Icon(Icons.search),
                title: Text(localizations.searchMessages),
                onTap: () {
                  Navigator.of(context).pop();
                  _openSearch();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<_ChatHeaderData> _loadTitle() async {
    // No `context`/Localizations lookups here: this runs from `initState`,
    // where inherited-widget lookups throw and would fail the whole future.
    final id = conversationTargetId(widget.conversationId);
    final isTeam =
        conversationIsTeam(widget.conversationId, widget.conversationType);
    try {
      if (isTeam) {
        final profile =
            await ref.read(teamRepositoryProvider).loadTeamProfile(id);
        final label = _firstNonBlank([profile.name, id]);
        _resolvedTitle = label;
        return _ChatHeaderData(
          label,
          profile.avatarUrl,
          avatarLabel: label,
          memberCount: profile.memberCount,
        );
      }
      final profile = await ref.read(friendRepositoryProvider).loadProfile(id);
      // Title: remark > name > account id. The avatar initials come from the
      // identity only, because a remark is not a name.
      final title = _firstNonBlank([profile.alias, profile.name, id]);
      _resolvedTitle = title;
      return _ChatHeaderData(
        title,
        profile.avatarUrl,
        avatarLabel: _firstNonBlank([profile.name, id]),
      );
    } catch (_) {
      return _ChatHeaderData(id, null, avatarLabel: id);
    }
  }

  /// First value that is neither null nor blank.
  static String _firstNonBlank(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) return value;
    }
    return '';
  }

  Future<void> _forwardMessage(ChatMessage message) async {
    if (!_canForwardMessage(message)) return;
    final result = await context.pushNamed<ContactSelectionResult>(
      UIKitRouteNames.contactSelector,
      queryParameters: {
        UIKitRouteParams.mode: ContactSelectorMode.forward.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.forward.name,
        UIKitRouteParams.maxSelection:
            ChatSelectionRules.maxTargetConversations.toString(),
      },
    );
    if (result == null || result.conversationIds.isEmpty) {
      return;
    }
    final controller = ref.read(
      chatControllerProvider(widget.conversationId).notifier,
    );
    await controller.forwardMessages([message.id], result.conversationIds);
    final comment = result.comment;
    if (comment != null && comment.isNotEmpty) {
      await controller.forwardText(comment, result.conversationIds);
    }
  }

  Future<void> _forwardTranslation(ChatMessage message) async {
    final text = message.translatedText;
    if (text == null || text.isEmpty) {
      return;
    }
    final result = await context.pushNamed<ContactSelectionResult>(
      UIKitRouteNames.contactSelector,
      queryParameters: {
        UIKitRouteParams.mode: ContactSelectorMode.forward.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.forward.name,
        UIKitRouteParams.maxSelection:
            ChatSelectionRules.maxTargetConversations.toString(),
      },
    );
    if (result == null || result.conversationIds.isEmpty) {
      return;
    }
    final controller = ref.read(
      chatControllerProvider(widget.conversationId).notifier,
    );
    await controller.forwardText(text, result.conversationIds);
    final comment = result.comment;
    if (comment != null && comment.isNotEmpty) {
      await controller.forwardText(comment, result.conversationIds);
    }
  }

  Future<void> _openSearch() async {
    final messageId = await context.pushNamed<String>(
      UIKitRouteNames.chatSearch,
      queryParameters: {
        UIKitRouteParams.conversationId: widget.conversationId,
      },
    );
    if (messageId == null || !mounted) {
      return;
    }
    await ref
        .read(chatControllerProvider(widget.conversationId).notifier)
        .loadAround(messageId);
    if (!mounted) return;
    _scrollToMessage(
      ref
              .read(chatControllerProvider(widget.conversationId))
              .highlightedMessageId ??
          messageId,
    );
  }

  /// Toggles the inline emoji panel; one page, no search and no favourites.
  void _showEmoji() {
    if (_isChatMuted) {
      return;
    }
    final next = !_emojiVisible;
    setState(() {
      _emojiVisible = next;
      if (next) _moreVisible = false;
    });
    if (next) {
      _inputFocus.unfocus();
    } else {
      _inputFocus.requestFocus();
    }
  }

  void _closeEmoji() {
    if (!_emojiVisible) return;
    setState(() => _emojiVisible = false);
  }

  void _onInputFocusChanged() {
    if (_inputFocus.hasFocus && (_emojiVisible || _moreVisible)) {
      setState(() {
        _emojiVisible = false;
        _moreVisible = false;
      });
    }
  }

  /// Deletes one user-perceived character before the cursor; emoji can span
  /// several code units (surrogates, variation selectors, ZWJ, skin tones).
  void _backspace() {
    final value = _inputController.value;
    final selection = value.selection;
    if (!selection.isValid) return;
    final text = value.text;
    var start = selection.start;
    final end = selection.end;
    if (start == end) {
      if (start == 0) return;
      start = _previousGraphemeStart(text, start);
    }
    final next = text.replaceRange(start, end, '');
    _inputController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start),
    );
  }

  static int _previousGraphemeStart(String text, int index) {
    var i = index;
    do {
      i = _stepBackOneCodePoint(text, i);
    } while (i > 0 && _sequenceContinuesAt(text, i));
    return i;
  }

  static int _stepBackOneCodePoint(String text, int index) {
    var i = index - 1;
    if (i > 0) {
      final unit = text.codeUnitAt(i);
      if (unit >= 0xDC00 && unit <= 0xDFFF) {
        final previous = text.codeUnitAt(i - 1);
        if (previous >= 0xD800 && previous <= 0xDBFF) i--;
      }
    }
    return i;
  }

  static bool _sequenceContinuesAt(String text, int i) {
    final rune = _runeAt(text, i);
    if (rune == 0xFE0F || rune == 0x200D) return true;
    if (rune >= 0x1F3FB && rune <= 0x1F3FF) return true;
    if (i > 0 && text.codeUnitAt(i - 1) == 0x200D) return true;
    return false;
  }

  static int _runeAt(String text, int i) {
    final unit = text.codeUnitAt(i);
    if (unit >= 0xD800 && unit <= 0xDBFF && i + 1 < text.length) {
      final next = text.codeUnitAt(i + 1);
      if (next >= 0xDC00 && next <= 0xDFFF) {
        return 0x10000 + ((unit - 0xD800) << 10) + (next - 0xDC00);
      }
    }
    return unit;
  }

  void _insertText(String value) {
    final current = _inputController.value;
    final start = current.selection.start >= 0
        ? current.selection.start
        : current.text.length;
    final end = current.selection.end >= 0
        ? current.selection.end
        : current.text.length;
    final next = current.text.replaceRange(start, end, value);
    _inputController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + value.length),
    );
  }

  /// Opens the @ member picker when the user has just typed `@`.
  ///
  /// The picker replaces the `@` with the selected `@name ` token. Dismissing
  /// it removes the lone trigger so the composer is left as it was.
  Future<void> _openMentionPicker(int triggerOffset) async {
    if (_mentionPickerOpen) {
      return;
    }
    _mentionPickerOpen = true;
    // Drop the keyboard first: a bottom sheet with the keyboard still open
    // would be pushed off screen, and the sheet's own search field is the
    // next focus target.
    _inputFocus.unfocus();
    try {
      final candidate = await showChatMentionPicker(
        context,
        teamId: conversationTargetId(widget.conversationId),
      );
      if (!mounted) {
        return;
      }
      if (candidate == null) {
        _inputController.removeDanglingAt(triggerOffset);
      } else {
        final value = _inputController.value;
        if (triggerOffset < value.text.length &&
            value.text[triggerOffset] == '@') {
          final end =
              value.selection.isValid && value.selection.end > triggerOffset
                  ? value.selection.end
                  : triggerOffset + 1;
          _inputController.insertMention(
            start: triggerOffset,
            end: end,
            accountId: candidate.accountId,
            name: candidate.name,
            isAll: candidate.isAll,
          );
        }
      }
    } finally {
      _mentionPickerOpen = false;
      if (mounted) {
        _inputFocus.requestFocus();
      }
    }
  }

  /// Detects a freshly typed `@` at the cursor and opens the member picker.
  void _maybeOpenMentionPicker(TextEditingValue value, String previous) {
    if (!conversationIsTeam(widget.conversationId, widget.conversationType) ||
        _mentionPickerOpen) {
      return;
    }
    final selection = value.selection;
    if (!selection.isCollapsed) {
      return;
    }
    final offset = selection.baseOffset;
    if (offset <= 0 || offset > value.text.length) {
      return;
    }
    if (value.text[offset - 1] != '@') {
      return;
    }
    // Only react to a single "@" inserted at the cursor. Pasting a longer
    // string must not steal focus.
    final trigger = offset - 1;
    if (trigger < 0 || trigger > previous.length) {
      return;
    }
    final expected =
        '${previous.substring(0, trigger)}@${previous.substring(trigger)}';
    if (expected != value.text) {
      return;
    }
    if (_inputController.mentions.any((mention) => mention.contains(trigger))) {
      return;
    }
    unawaited(_openMentionPicker(trigger));
  }

  void _toggleSelection(String id) {
    setState(() {
      if (!_selected.add(id)) {
        _selected.remove(id);
      }
    });
  }

  List<ChatMessage> _selectedMessages() {
    final messages = ref
        .read(chatControllerProvider(widget.conversationId))
        .messages
        .where((message) => _selected.contains(message.id));
    return ChatSelectionRules.sortByTimestamp(messages);
  }

  Future<void> _showForwardValidationFailure(
    List<ChatMessage> invalid,
  ) async {
    if (invalid.isEmpty || !mounted) {
      return;
    }
    final localizations = ChatKitLocalizations.of(context)!;
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(localizations.cannotForwardMessages),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localizations.confirm),
          ),
        ],
      ),
    );
    if (remove == true && mounted) {
      setState(() {
        _selected.removeAll(invalid.map((message) => message.id));
      });
    }
  }

  void _showForwardLimit(int limit) {
    if (!mounted) return;
    final localizations = ChatKitLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(localizations.forwardSelectionLimit(limit))),
      );
  }

  Future<void> _forwardSelectedOneByOne() async {
    final selected = _selectedMessages();
    if (selected.isEmpty) return;
    if (selected.length > ChatSelectionRules.maxOneByOneMessages) {
      _showForwardLimit(ChatSelectionRules.maxOneByOneMessages);
      return;
    }
    final invalid =
        selected.where(ChatSelectionRules.cannotForwardOneByOne).toList();
    if (invalid.isNotEmpty) {
      await _showForwardValidationFailure(invalid);
      return;
    }
    await _forwardMessages(selected, merge: false);
  }

  Future<void> _mergeForwardSelected() async {
    final selected = _selectedMessages();
    if (selected.isEmpty) return;
    if (selected.length > ChatSelectionRules.maxMergedMessages) {
      _showForwardLimit(ChatSelectionRules.maxMergedMessages);
      return;
    }
    final invalid =
        selected.where(ChatSelectionRules.cannotMergeForward).toList();
    if (invalid.isNotEmpty) {
      await _showForwardValidationFailure(invalid);
      return;
    }
    await _forwardMessages(selected, merge: true);
  }

  Future<void> _forwardMessages(
    List<ChatMessage> messages, {
    required bool merge,
  }) async {
    if (!mounted || messages.isEmpty) return;
    final result = await context.pushNamed<ContactSelectionResult>(
      UIKitRouteNames.contactSelector,
      queryParameters: {
        UIKitRouteParams.mode: ContactSelectorMode.forward.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.forward.name,
        UIKitRouteParams.maxSelection:
            ChatSelectionRules.maxTargetConversations.toString(),
      },
    );
    if (result == null || result.conversationIds.isEmpty || !mounted) {
      return;
    }
    final ids = messages.map((message) => message.id).toList(growable: false);
    final controller = ref.read(
      chatControllerProvider(widget.conversationId).notifier,
    );
    await controller.forwardMessages(
      ids,
      result.conversationIds,
      merge: merge,
    );
    final comment = result.comment;
    if (comment != null && comment.isNotEmpty) {
      await controller.forwardText(comment, result.conversationIds);
    }
    if (mounted) {
      setState(_selected.clear);
    }
  }

  Future<void> _deleteSelected() async {
    final selected = _selectedMessages();
    final deletable =
        selected.where(ChatSelectionRules.canDelete).toList(growable: false);
    if (deletable.isEmpty) {
      return;
    }
    if (!await _confirmDeleteMessage(deletable.length)) {
      return;
    }
    final controller = ref.read(
      chatControllerProvider(widget.conversationId).notifier,
    );
    for (final message in deletable) {
      await controller.delete(message.id);
    }
    if (mounted) {
      setState(_selected.clear);
    }
  }

  Future<void> _restoreDraft() async {
    final draft = await _draftStore?.read(widget.conversationId);
    if (!mounted || draft == null || draft.text.isEmpty) {
      return;
    }
    if (_inputController.text.isEmpty) {
      _inputController.text = draft.text;
      _inputController.selection = TextSelection.collapsed(
        offset: draft.text.length,
      );
      _inputController.setMentions(draft.mentions);
    }
  }

  void _onInputChanged() {
    final value = _inputController.value;
    final previous = _lastComposerText;
    _lastComposerText = value.text;
    _maybeOpenMentionPicker(value, previous);
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 500), () {
      unawaited(
        _draftStore?.write(
              widget.conversationId,
              ChatDraft(
                text: _inputController.text,
                mentions: _inputController.mentions,
              ),
            ) ??
            Future<void>.value(),
      );
    });
    if (widget.conversationType != 'p2p') {
      return;
    }
    final service = ref.read(chatTypingServiceProvider);
    _typingTimer?.cancel();
    final typing = _inputController.text.trim().isNotEmpty;
    unawaited(service.sendTyping(widget.conversationId, typing));
    if (!typing) {
      return;
    }
    _typingTimer = Timer(const Duration(seconds: 2), () {
      unawaited(service.sendTyping(widget.conversationId, false));
    });
  }

  /// Whether the current account is blocked from sending in this group.
  bool get _isChatMuted {
    if (!conversationIsTeam(widget.conversationId, widget.conversationType)) {
      return false;
    }
    final teamId = conversationTargetId(widget.conversationId);
    return ref.read(chatMutedProvider(teamId)).valueOrNull ?? false;
  }

  /// Drops composer state when the group mute turns on, matching the domestic
  /// client which clears the input as soon as `mute` becomes true.
  void _clearForMute() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_inputController.text.isNotEmpty) {
        _inputController.clear();
      }
      unawaited(
        _draftStore?.clear(widget.conversationId) ?? Future<void>.value(),
      );
      if (_inputFocus.hasFocus) {
        _inputFocus.unfocus();
      }
      if (_emojiVisible || _moreVisible || _replyTo != null) {
        setState(() {
          _emojiVisible = false;
          _moreVisible = false;
          _replyTo = null;
        });
      }
    });
  }

  Future<void> _send() async {
    if (_isChatMuted) {
      return;
    }
    final text = _inputController.text;
    if (text.trim().isEmpty) {
      return;
    }
    final controller =
        ref.read(chatControllerProvider(widget.conversationId).notifier);
    final localizations = ChatKitLocalizations.of(context)!;
    final replying = _replyTo;
    final reply = replying == null
        ? null
        : ChatReplyInfo(
            messageId: replying.id,
            senderId: replying.senderId,
            senderName: _replySenderName(replying, localizations.me),
            summary: _messageSummary(replying, localizations),
          );
    final message = await controller.sendText(
      text,
      mentions: _inputController.mentions,
      reply: reply,
    );
    if (message != null) {
      _scrollToLatest();
      _inputController.clear();
      unawaited(
          _draftStore?.clear(widget.conversationId) ?? Future<void>.value());
      setState(() => _replyTo = null);
    }
  }

  /// Toggles the inline Figma "more" panel (`23535-9787`). The plus button
  /// turns into the close glyph while the panel is open.
  void _toggleMore() {
    if (_isChatMuted) {
      return;
    }
    final next = !_moreVisible;
    setState(() {
      _moreVisible = next;
      if (next) _emojiVisible = false;
    });
    if (next) {
      _inputFocus.unfocus();
    } else {
      _inputFocus.requestFocus();
    }
  }

  /// The camera entry captures either a still photo or a video. The system
  /// camera opened by `image_picker` only handles one mode per call, so the
  /// entry first asks which mode to use.
  Future<void> _showCameraOptions() async {
    if (!mounted) return;
    if (_isChatMuted) return;
    _inputFocus.unfocus();
    final localizations = ChatKitLocalizations.of(context)!;
    final action = await showModalBottomSheet<_CameraMode>(
      context: context,
      backgroundColor: ChatTheme.cardBackground,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                key: const ValueKey('chat-camera-photo'),
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(localizations.takePhoto),
                onTap: () => Navigator.of(sheetContext).pop(_CameraMode.photo),
              ),
              ListTile(
                key: const ValueKey('chat-camera-video'),
                leading: const Icon(Icons.videocam_outlined),
                title: Text(localizations.recordVideo),
                onTap: () => Navigator.of(sheetContext).pop(_CameraMode.video),
              ),
              const Divider(height: 1),
              ListTile(
                key: const ValueKey('chat-camera-cancel'),
                title: Text(
                  localizations.cancel,
                  textAlign: TextAlign.center,
                ),
                onTap: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _CameraMode.photo:
        await _pickImage(ChatMediaSource.camera);
      case _CameraMode.video:
        await _pickVideo(ChatMediaSource.camera);
    }
  }

  Future<void> _pickImage(ChatMediaSource source) async {
    final picked = await resolveChatMediaCapability(
      ref.read(chatMediaCapabilityProvider),
    ).pickImage(source: source);
    if (picked == null) {
      return;
    }
    await _sendImageFile(picked);
  }

  Future<void> _pickVideo(ChatMediaSource source) async {
    final picked = await resolveChatMediaCapability(
      ref.read(chatMediaCapabilityProvider),
    ).pickVideo(source: source);
    if (picked == null) {
      return;
    }
    await _sendVideoFile(picked);
  }

  Future<void> _sendImageFile(ChatMediaAsset picked) async {
    final size = await _imageSize(picked.path);
    await _sendAttachment(
      ChatSendRequest(
        conversationId: widget.conversationId,
        type: ChatMessageType.image,
        attachment: ChatAttachment(
          localPath: picked.path,
          fileName: picked.fileName,
          size: await File(picked.path).length(),
          width: size?.width.round(),
          height: size?.height.round(),
        ),
      ),
    );
  }

  Future<void> _sendVideoFile(ChatMediaAsset picked) async {
    final info = await _videoInfo(picked.path);
    await _sendAttachment(
      ChatSendRequest(
        conversationId: widget.conversationId,
        type: ChatMessageType.video,
        attachment: ChatAttachment(
          localPath: picked.path,
          fileName: picked.fileName,
          size: await File(picked.path).length(),
          duration: info?.duration.inMilliseconds,
          width: info?.size.width.round(),
          height: info?.size.height.round(),
        ),
      ),
    );
  }

  /// Figma's "Album" tile accepts both pictures and videos from the gallery.
  Future<void> _pickAlbumMedia() async {
    if (_isChatMuted) return;
    final picked = await resolveChatMediaCapability(
      ref.read(chatMediaCapabilityProvider),
    ).pickMedia();
    if (picked == null) {
      return;
    }
    final extension = picked.path.split('.').last.toLowerCase();
    final isVideo = (picked.mimeType?.startsWith('video/') ?? false) ||
        const {
          'mp4',
          'mov',
          'm4v',
          '3gp',
          '3g2',
          'webm',
          'mkv',
          'avi',
        }.contains(extension);
    if (!isVideo) {
      await _sendImageFile(picked);
      return;
    }
    await _sendVideoFile(picked);
  }

  Future<void> _pickFile() async {
    if (_isChatMuted) return;
    final file = await resolveChatMediaCapability(
      ref.read(chatMediaCapabilityProvider),
    ).pickFile();
    if (file == null) {
      return;
    }
    await _sendAttachment(
      ChatSendRequest(
        conversationId: widget.conversationId,
        type: ChatMessageType.file,
        attachment: ChatAttachment(
          localPath: file.path,
          fileName: file.fileName,
          size: file.size,
        ),
      ),
    );
  }

  Future<void> _toggleRecording() async {
    if (_isChatMuted) {
      return;
    }
    if (_recording) {
      await _finishRecording(cancel: false);
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    if (_isChatMuted) {
      return;
    }
    if (_recording) return;
    try {
      final recorder = _recorder ??= await resolveChatMediaCapability(
        ref.read(chatMediaCapabilityProvider),
      ).createVoiceRecorder();
      if (recorder == null || !await recorder.hasPermission()) return;
      await recorder.start();
      _recordingStarted = DateTime.now();
      _recordingElapsedMs = 0;
      _recordingLevels
        ..clear()
        ..addAll(List<double>.filled(AudioWaveforms.barCount, .08));
      _cancelRecording = false;
      // Real volume drives the bars while recording.
      _amplitudeSub = recorder.amplitude.listen((amplitude) {
        final level = AudioWaveforms.levelFromDecibels(amplitude);
        if (!mounted) return;
        setState(() {
          _recordingLevels.add(level);
          if (_recordingLevels.length > 240) _recordingLevels.removeAt(0);
        });
      });
      _recordingTicker = Timer.periodic(const Duration(milliseconds: 100), (_) {
        if (!mounted) return;
        setState(() => _recordingElapsedMs += 100);
        if (_recordingElapsedMs >= _maxVoiceMs) {
          unawaited(_finishRecording(cancel: false));
        }
      });
      if (mounted) setState(() => _recording = true);
    } catch (_) {
      if (mounted) setState(() => _recording = false);
    }
  }

  void _onVoiceMove(double dy) {
    final cancel = dy < -40;
    if (cancel != _cancelRecording) {
      setState(() => _cancelRecording = cancel);
    }
  }

  Future<void> _finishRecording({required bool cancel}) async {
    final recorder = _recorder;
    if (!_recording || recorder == null) return;
    await _amplitudeSub?.cancel();
    _amplitudeSub = null;
    _recordingTicker?.cancel();
    _recordingTicker = null;
    final path = await recorder.stop();
    final started = _recordingStarted;
    final elapsed = _recordingElapsedMs;
    final levels = List<double>.of(_recordingLevels);
    final shouldCancel = cancel || _cancelRecording;
    if (mounted) {
      setState(() {
        _recording = false;
        _cancelRecording = false;
        _recordingStarted = null;
        _recordingElapsedMs = 0;
      });
    }
    if (shouldCancel || path == null || started == null) return;
    if (elapsed < _minVoiceMs) {
      if (!mounted) return;
      final localizations = ChatKitLocalizations.of(context);
      if (localizations != null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(localizations.voiceTooShort)),
          );
      }
      return;
    }
    AudioWaveforms.store(path, levels);
    await _sendAttachment(
      ChatSendRequest(
        conversationId: widget.conversationId,
        type: ChatMessageType.audio,
        attachment: ChatAttachment(
          localPath: path,
          fileName: path.split('/').last,
          duration: elapsed.clamp(_minVoiceMs, _maxVoiceMs),
        ),
      ),
    );
  }

  /// The reply reference for the message currently being quoted, if any.
  ChatReplyInfo? get _replyInfo {
    final replying = _replyTo;
    if (replying == null) return null;
    final localizations = ChatKitLocalizations.of(context);
    return ChatReplyInfo(
      messageId: replying.id,
      senderId: replying.senderId,
      senderName: _replySenderName(replying, localizations?.me ?? ''),
      summary: localizations == null
          ? (replying.text ?? '')
          : _messageSummary(replying, localizations),
    );
  }

  /// Best-effort display name stored as a hint when the quote is created.
  ///
  /// A direct chat already resolved the peer name for the header; a group must
  /// keep the quoted message's sender, never the team title.
  String _replySenderName(ChatMessage message, String selfName) {
    if (message.isOutgoing) {
      return selfName;
    }
    final isTeam =
        conversationIsTeam(widget.conversationId, widget.conversationType);
    final sender = _firstNonBlank([message.senderName, message.senderId]);
    return isTeam ? sender : _firstNonBlank([_resolvedTitle, sender]);
  }

  /// Sends any attachment and applies the same bookkeeping as a text send:
  /// the quote is attached and the composer state is cleared on success.
  Future<void> _sendAttachment(ChatSendRequest request) async {
    if (_isChatMuted) {
      return;
    }
    final controller = ref.read(
      chatControllerProvider(widget.conversationId).notifier,
    );
    final message = await controller.send(
      ChatSendRequest(
        conversationId: request.conversationId,
        type: request.type,
        text: request.text,
        attachment: request.attachment,
        mentions: request.mentions,
        reply: request.reply ?? _replyInfo,
      ),
    );
    if (message == null || !mounted) return;
    _scrollToLatest();
    _inputController.clear();
    unawaited(
      _draftStore?.clear(widget.conversationId) ?? Future<void>.value(),
    );
    setState(() => _replyTo = null);
  }

  Future<ui.Size?> _imageSize(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      return ui.Size(
        frame.image.width.toDouble(),
        frame.image.height.toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<VideoPlayerValue?> _videoInfo(String path) async {
    final controller = VideoPlayerController.file(File(path));
    try {
      await controller.initialize();
      return controller.value;
    } catch (_) {
      return null;
    } finally {
      await controller.dispose();
    }
  }

  void _showReactions(ChatController controller, ChatMessage message) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              for (final emoji in kQuickReactions)
                InkWell(
                  onTap: () {
                    controller.addReaction(message.id, emoji);
                    Navigator.of(context).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: ReactionEmoji(emoji: emoji, size: 28),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // ignore: unused_element
  void _showActions(ChatMessage message, ChatController controller) {
    final localizations = ChatKitLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_canSelectMessage(message))
                  ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(localizations.select),
                    onTap: () {
                      Navigator.of(context).pop();
                      _toggleSelection(message.id);
                    },
                  ),
                if (_isSettledMessage(message) &&
                    message.type == ChatMessageType.text)
                  ListTile(
                    leading: const Icon(Icons.copy),
                    title: Text(localizations.copy),
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: message.text ?? ''),
                      );
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                if (_canReplyToMessage(message))
                  ListTile(
                    leading: const Icon(Icons.reply),
                    title: Text(localizations.reply),
                    onTap: () {
                      setState(() => _replyTo = message);
                      Navigator.of(context).pop();
                    },
                  ),
                if (_canPinMessage(message))
                  ListTile(
                    leading: Icon(
                      message.pinned ? Icons.push_pin : Icons.push_pin_outlined,
                    ),
                    title: Text(
                      message.pinned ? localizations.unpin : localizations.pin,
                    ),
                    onTap: () {
                      if (message.pinned) {
                        controller.unpin(message.id);
                      } else {
                        controller.pin(message.id);
                      }
                      Navigator.of(context).pop();
                    },
                  ),
                if (_canFavoriteMessage(message))
                  ListTile(
                    leading: const Icon(Icons.star_border),
                    title: Text(localizations.favorite),
                    onTap: () {
                      controller.favorite(message.id);
                      Navigator.of(context).pop();
                    },
                  ),
                if (_isSettledMessage(message) &&
                    message.type == ChatMessageType.text)
                  ListTile(
                    leading: const Icon(Icons.translate),
                    title: Text(
                      message.translatedText == null
                          ? localizations.translate
                          : localizations.hideTranslation,
                    ),
                    onTap: () {
                      if (message.translatedText == null) {
                        final language =
                            Localizations.localeOf(context).languageCode;
                        controller.translate(message.id, language);
                      } else {
                        controller.hideTranslation(message.id);
                      }
                      Navigator.of(context).pop();
                    },
                  ),
                if (_isSettledMessage(message) &&
                    message.translatedText != null)
                  ListTile(
                    leading: const Icon(Icons.forward),
                    title: Text(localizations.forwardTranslation),
                    onTap: () {
                      Navigator.of(context).pop();
                      _forwardTranslation(message);
                    },
                  ),
                if (_isSettledMessage(message) &&
                    message.type == ChatMessageType.audio)
                  ListTile(
                    leading: const Icon(Icons.text_fields),
                    title: Text(localizations.voiceToText),
                    onTap: () {
                      controller.speechToText(message.id);
                      Navigator.of(context).pop();
                    },
                  ),
                if (_isSettledMessage(message) &&
                    widget.conversationType != 'team' &&
                    ref.read(chatCallCapabilityProvider)?.isAvailable == true)
                  ListTile(
                    leading: const Icon(Icons.call),
                    title: Text(localizations.voiceCall),
                    onTap: () {
                      Navigator.of(context).pop();
                      ref
                          .read(chatControllerProvider(widget.conversationId)
                              .notifier)
                          .startCall(video: false);
                    },
                  ),
                if (_isSettledMessage(message) &&
                    message.type != ChatMessageType.notification &&
                    message.type != ChatMessageType.tip)
                  ListTile(
                    leading: const Icon(Icons.emoji_emotions_outlined),
                    title: Text(localizations.react),
                    onTap: () {
                      Navigator.of(context).pop();
                      _showReactions(controller, message);
                    },
                  ),
                if (message.isOutgoing && _isSettledMessage(message))
                  ListTile(
                    leading: const Icon(Icons.undo),
                    title: Text(localizations.recall),
                    onTap: () {
                      controller.recall(message.id);
                      Navigator.of(context).pop();
                    },
                  ),
                if (_canDeleteMessage(message))
                  ListTile(
                    leading: const Icon(Icons.delete_outline),
                    title: Text(localizations.delete),
                    onTap: () async {
                      Navigator.of(context).pop();
                      await _deleteMessage(message, controller);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _CameraMode { photo, video }
