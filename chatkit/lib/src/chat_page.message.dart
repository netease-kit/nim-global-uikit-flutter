part of 'chat_page.dart';

/// Whether [message] is a system line that is rendered without a sender
/// avatar or nickname (matching the domestic client's `_hideAvatarMessage`).
bool _isSystemMessage(ChatMessage message) {
  return message.type == ChatMessageType.notification ||
      message.type == ChatMessageType.tip;
}

/// Resolves and renders the localized text of a team notification.
///
/// NIM stores notification content in the attachment rather than in `text`;
/// the domestic client resolves it asynchronously from the attachment and the
/// member display names. We keep the same behavior and fall back to the raw
/// text (or an unknown label) when the payload or names are unavailable.
class _NotificationText extends ConsumerWidget {
  const _NotificationText({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ChatKitLocalizations.of(context)!;
    final style = TextStyle(
      color: ChatTheme.secondaryText,
      fontSize: 12,
    );
    final notification = message.notification;
    if (notification == null) {
      return Text(
        message.text ?? l10n.chatNotificationUnknown,
        maxLines: null,
        textAlign: TextAlign.center,
        style: style,
      );
    }
    final content = ref.watch(
      chatNotificationContentProvider(
        ChatNotificationLookup(
          teamId: conversationTargetId(message.conversationId),
          senderId: message.senderId,
          notification: notification,
        ),
      ),
    );
    final accountId = ref.watch(currentAccountIdProvider);
    final String text;
    if (content.hasValue) {
      text = formatChatNotification(
        l10n: l10n,
        message: message,
        content: content.requireValue,
        currentAccountId: accountId,
      );
    } else if (content.hasError) {
      text = message.text ?? l10n.chatNotificationUnknown;
    } else {
      text = message.text ?? '';
    }
    return Text(
      text,
      maxLines: null,
      textAlign: TextAlign.center,
      style: style,
    );
  }
}

class _MessageRow extends ConsumerWidget {
  const _MessageRow({
    super.key,
    required this.message,
    required this.conversationType,
    required this.showSender,
    required this.selectionMode,
    required this.selected,
    required this.highlighted,
    required this.onSelect,
    required this.onLongPress,
    required this.onReact,
    required this.onReactPicker,
    required this.onRetry,
  });

  final ChatMessage message;
  final String? conversationType;

  /// Whether this message starts a run from its sender and therefore carries
  /// the avatar and nickname. A continuation of the same sender hides both.
  final bool showSender;

  final bool selectionMode;
  final bool selected;
  final bool highlighted;
  final VoidCallback onSelect;
  final ValueChanged<Offset> onLongPress;

  /// Adds or toggles one emoji reaction.
  final ValueChanged<String> onReact;

  /// Opens the emoji picker for this message.
  final VoidCallback onReactPicker;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (message.type == ChatMessageType.notification) {
      // Domestic system lines (tips / notifications) are plain grey text
      // without an avatar, nickname or bubble. The list already adds 8pt of
      // horizontal padding, so another 8pt matches the domestic 16pt inset.
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 8),
        child: SizedBox(
          width: double.infinity,
          child: _NotificationText(message: message),
        ),
      );
    }
    if (_isSystemMessage(message)) {
      // Tips are plain grey text without an avatar, nickname or bubble.
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 8),
        child: SizedBox(
          width: double.infinity,
          child: Text(
            message.text ?? '',
            maxLines: null,
            textAlign: TextAlign.start,
            style: TextStyle(
              color: ChatTheme.secondaryText,
              fontSize: 12,
            ),
          ),
        ),
      );
    }
    final outgoing = message.isOutgoing;
    final isGroup =
        conversationIsTeam(message.conversationId, conversationType);
    // Group senders are labelled the way the domestic client does it: friend
    // remark > group nickname > account name > account id, with the global
    // profile avatar. The lookup is cached per member.
    ChatSenderIdentity? sender;
    if (!outgoing && isGroup && showSender) {
      sender = ref
          .watch(
            chatSenderIdentityProvider(
              ChatSenderLookup(
                teamId: conversationTargetId(message.conversationId),
                accountId: message.senderId,
              ),
            ),
          )
          .valueOrNull;
    }
    final senderName = sender?.name ?? message.senderName ?? message.senderId;
    final senderAvatar = sender?.avatarUrl ?? message.senderAvatar;
    final senderAvatarLabel =
        sender?.avatarLabel ?? message.senderName ?? message.senderId;
    final receipt = message.receipt;
    final showsAvatar = !outgoing && isGroup;
    final memberCount = isGroup
        ? ref
            .watch(
              chatTeamMemberCountProvider(
                conversationTargetId(message.conversationId),
              ),
            )
            .valueOrNull
        : null;
    final receiptLimitReached =
        isGroup && (memberCount ?? 0) >= chatTeamReceiptMaxMembers;
    // Before the server receipt arrives, fall back to the group size (minus
    // the sender) so the mark still represents a real read/unread ratio and
    // stays tappable instead of looking like a dead grey dot.
    final groupTotalCount =
        isGroup ? ((memberCount ?? 0) > 1 ? (memberCount! - 1) : 0) : 1;
    final readCount = receipt?.readCount ?? 0;
    final totalCount = isGroup
        ? ((receipt?.totalCount ?? 0) > 0
            ? receipt!.totalCount
            : groupTotalCount)
        : 1;
    final fullyRead = totalCount > 0 && readCount >= totalCount;
    // Figma centers the selector on a message that has no avatar row. A group
    // input message keeps it aligned with its 32pt avatar instead.
    final centerSelector = selectionMode && !showsAvatar;
    // Figma: an outgoing bubble carries the read receipt mark at its
    // bottom-left. A sending or failed message has no meaningful receipt yet,
    // so only settled messages show it. A group message without a loaded
    // receipt starts as the empty ring (unread) and upgrades when the team
    // receipt arrives; hiding it made freshly sent messages look as if the
    // read state did not exist at all.
    final showReceipt = outgoing &&
        !message.revoked &&
        message.readReceiptEnabled &&
        !receiptLimitReached &&
        message.status != ChatMessageStatus.sending &&
        message.status != ChatMessageStatus.failed;
    final canOpenReadStatus =
        isGroup && showReceipt && !selectionMode && !fullyRead;
    final bubble = GestureDetector(
      onLongPressStart: (details) => onLongPress(details.globalPosition),
      onTap: selectionMode
          ? onSelect
          : message.type == ChatMessageType.image
              ? () => context.pushNamed(
                    UIKitRouteNames.chatImage,
                    queryParameters: {
                      UIKitRouteParams.conversationId: message.conversationId,
                      UIKitRouteParams.messageId: message.id,
                    },
                  )
              : message.type == ChatMessageType.mergedForward
                  ? () {
                      final raw = message.attachment?.raw;
                      final parsed = ChatMergedForwardData.fromRaw(raw);
                      if (parsed.messageIds.isEmpty &&
                          parsed.abstracts.isEmpty &&
                          (raw == null || raw.isEmpty)) {
                        return;
                      }
                      context.pushNamed(
                        UIKitRouteNames.chatForward,
                        queryParameters: {
                          // Pass only the source message ID. The detail page
                          // reloads its attachment and downloads the domestic
                          // merged file, avoiding oversized query parameters.
                          UIKitRouteParams.messageId: message.id,
                        },
                      );
                    }
                  : message.type == ChatMessageType.video
                      ? () => context.pushNamed(
                            UIKitRouteNames.chatVideo,
                            queryParameters: {
                              UIKitRouteParams.conversationId:
                                  message.conversationId,
                              UIKitRouteParams.messageId: message.id,
                            },
                          )
                      : null,
      child: _Bubble(
        message: message,
        conversationType: conversationType,
        highlighted: highlighted,
      ),
    );
    final children = <Widget>[
      if (selectionMode)
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, end: 12),
          child: SizedBox(
            height: showsAvatar ? 32 : 40,
            child: Center(
              child: ChatSelector(
                key: ValueKey('chat-select-${message.id}'),
                selected: selected,
                onTap: onSelect,
              ),
            ),
          ),
        ),
      // Figma: only group chats show sender avatars; a direct chat has none.
      // A run from one sender shares the avatar of its first message, and the
      // following bubbles keep the same left edge (avatar 32 + 8 gap).
      if (showsAvatar) ...[
        if (showSender)
          ChatAvatar(
            title: senderAvatarLabel,
            avatarUrl: senderAvatar,
            // Domestic group message avatar: 32pt, last two characters of the
            // account name and a palette colour derived from the account id.
            size: 32,
            initials: _domesticAvatarInitials(senderAvatarLabel),
            backgroundColor: _domesticAvatarColor(message.senderId),
          )
        else
          const SizedBox(width: 32),
        const SizedBox(width: 8),
      ],
      // Expanded (not Flexible): a loose Flexible shrinks the column to its
      // intrinsic width, which left outgoing bubbles sitting at the row start.
      Expanded(
        child: Column(
          crossAxisAlignment:
              outgoing ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (isGroup && !outgoing && showSender)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 2),
                child: Text(
                  senderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    // Domestic sender name: 12pt #999999.
                    color: ChatTheme.secondaryText,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            if (showReceipt)
              // Figma: the mark sits outside the bubble, bottom-aligned with
              // it and separated by a 4pt gap.
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    // Figma places the 16pt mark in a 24pt slot, right-aligned
                    // and flush with the bubble bottom.
                    child: SizedBox(
                      key: const ValueKey('chat-receipt-box'),
                      width: 24,
                      height: 16,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: ChatReadStatus(
                          isGroup: isGroup,
                          readCount: readCount,
                          totalCount: totalCount,
                          onTap: canOpenReadStatus
                              ? () => _openReadStatus(context, ref)
                              : null,
                        ),
                      ),
                    ),
                  ),
                  Flexible(child: bubble),
                ],
              )
            else
              bubble,
            if (message.pinned) _PinnedLabel(message: message),
            // Aggregated quick reactions (快捷评论) sit directly under the
            // bubble, aligned to the side the bubble is on.
            if (!message.revoked && message.reactions.isNotEmpty)
              // Figma overlaps the chips with the bubble's bottom edge by 8pt.
              Transform.translate(
                offset: const Offset(0, -8),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 4),
                  child: ReactionsBar(
                    reactions: message.reactions,
                    outgoing: outgoing,
                    onAdd: onReactPicker,
                    onToggle: (emoji) => onReact(emoji),
                  ),
                ),
              ),
            // NOTE: the failure dot is driven purely by ChatMessageStatus.
            // If a delivered message still shows it, inspect
            // ChatMessageMapper._status in chatcore before touching this UI.
            if (outgoing && message.status == ChatMessageStatus.failed)
              GestureDetector(
                onTap: onRetry,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 4, end: 4),
                  child: Icon(
                    Icons.error,
                    color: ChatTheme.danger,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
      if (outgoing) const SizedBox(width: 8),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            outgoing ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: centerSelector
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Future<void> _openReadStatus(BuildContext context, WidgetRef ref) async {
    final controller =
        ref.read(chatControllerProvider(message.conversationId).notifier);
    // Fetch once before opening so the bubble counts are current. The page
    // also accepts a null initial value and reloads its own detail.
    final detail = await controller.loadTeamReceiptDetail(message.id);
    if (!context.mounted) {
      return;
    }
    await context.pushNamed(
      UIKitRouteNames.chatReadStatus,
      queryParameters: {
        UIKitRouteParams.conversationId: message.conversationId,
        UIKitRouteParams.messageId: message.id,
      },
      extra: detail,
    );
  }
}

/// Figma `23808-12309`: the pinned footer sits outside and below the bubble.
///
/// It is a blue pin glyph followed by `<operator> Pinned` in 13pt #333333.
/// The operator is the user who pinned the message, not the message sender.
class _PinnedLabel extends ConsumerWidget {
  const _PinnedLabel({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ChatKitLocalizations.of(context)!;
    final operatorId = message.pinnedBy?.trim();
    final currentAccountId = ref.watch(currentAccountIdProvider);
    ChatSenderIdentity? identity;
    final isSelf = operatorId != null &&
        operatorId.isNotEmpty &&
        operatorId == currentAccountId;
    if (operatorId != null && operatorId.isNotEmpty && !isSelf) {
      identity = ref
          .watch(
            chatMessageSenderProvider(
              ChatMessageSenderLookup(
                conversationId: message.conversationId,
                accountId: operatorId,
              ),
            ),
          )
          .valueOrNull;
    }
    final operatorName = identity?.name.trim();
    final label = isSelf
        ? localizations.pinnedBy(localizations.me)
        : operatorName != null && operatorName.isNotEmpty
            ? localizations.pinnedBy(operatorName)
            : localizations.pinned;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            'assets/icons/chat_pin.svg',
            package: 'chatkit',
            width: 16,
            height: 16,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ChatTheme.labelText,
                fontSize: 13,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.conversationType,
    this.highlighted = false,
    this.forceIncoming = false,
  });

  final ChatMessage message;
  final String? conversationType;
  final bool highlighted;

  /// Merged-forward records render every source message as an incoming
  /// bubble, including messages that were sent by the current user.
  final bool forceIncoming;

  /// Image and video bubbles keep their own rounded chrome instead of the
  /// coloured chat bubble: Figma shows an image as a bare 20pt thumbnail and
  /// the domestic video item uses a 12pt thumbnail with a play overlay.
  bool get _isMedia =>
      message.type == ChatMessageType.image ||
      message.type == ChatMessageType.video;

  /// File and merged-forward bubbles use the domestic white card.
  bool get _isCard =>
      message.type == ChatMessageType.file ||
      message.type == ChatMessageType.mergedForward;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // The available row width is the Figma bubble constraint. Falling
        // back to the legacy 72% cap only when the overlay has no bound.
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width * .72;
        return _build(context, width);
      },
    );
  }

  Widget _build(BuildContext context, double width) {
    final localizations = ChatKitLocalizations.of(context)!;
    final outgoing = message.isOutgoing && !forceIncoming;
    // Reply/translation need a real bubble behind them to stay legible, so
    // media falls back to the coloured bubble in those cases. The pinned
    // footer lives outside the bubble, so it does not affect media chrome.
    final hasExtras = message.reply != null ||
        message.translatedText != null ||
        message.transcription != null;
    final media = _isMedia && !hasExtras;
    final card = _isCard;
    final textColor = media || card
        ? ChatTheme.incomingText
        : (outgoing ? ChatTheme.outgoingText : ChatTheme.incomingText);
    final body = message.revoked
        ? Text(
            localizations.messageRecalled,
            style: TextStyle(
              color: textColor.withValues(alpha: 0.8),
              fontStyle: FontStyle.italic,
            ),
          )
        : _content(context, textColor, width, outgoing);
    // The bubble is as wide as the wider of the body and the quote: an
    // IntrinsicWidth measures both, then stretch makes the shorter one fill it.
    final child = IntrinsicWidth(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (message.reply != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ReplyQuote(
                reply: message.reply!,
                conversationId: message.conversationId,
                conversationType: conversationType,
                // A white card bubble needs dark quote text even when the
                // message is outgoing.
                onDark: outgoing && !card,
              ),
            ),
          body,
          if (message.attachment != null &&
              (message.attachment!.status == ChatAttachmentStatus.uploading ||
                  (message.attachment!.progress > 0 &&
                      message.attachment!.progress < 1)))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: LinearProgressIndicator(
                value: message.attachment!.progress == 0
                    ? null
                    : message.attachment!.progress,
                minHeight: 3,
                color: media || card ? ChatTheme.primary : textColor,
                backgroundColor: (media || card ? ChatTheme.primary : textColor)
                    .withValues(alpha: 0.2),
              ),
            ),
          if (message.translatedText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                message.translatedText!,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.85),
                  fontSize: 13,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          if (message.transcription != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                message.transcription!,
                style: TextStyle(
                  color: textColor.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );

    final BorderRadius radius;
    final EdgeInsets padding;
    final BoxDecoration decoration;
    if (media) {
      radius = BorderRadius.circular(
        message.type == ChatMessageType.video ? 12 : 20,
      );
      padding = EdgeInsets.zero;
      decoration = BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 4),
        ],
      );
    } else if (card) {
      // Domestic file/merged-forward card: white, 8pt radius, hairline border.
      radius = BorderRadius.circular(8);
      padding = const EdgeInsets.only(left: 12, top: 10, right: 8, bottom: 10);
      decoration = BoxDecoration(
        color: ChatTheme.cardBackground,
        borderRadius: radius,
        border: Border.all(
          color: highlighted ? ChatTheme.primary : ChatTheme.cardBorder,
          width: highlighted ? 1.5 : 0.5,
        ),
      );
    } else {
      // Figma: bubble content padding is 8pt vertical and 12pt horizontal.
      radius = _bubbleBorderRadius(context, outgoing);
      padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      decoration = BoxDecoration(
        color: outgoing ? ChatTheme.outgoingBubble : ChatTheme.incomingBubble,
        border: highlighted
            ? Border.all(color: ChatTheme.primary, width: 1.5)
            : null,
        // Figma pinches the corner on the sender's side: top-left for an
        // incoming bubble, bottom-right for an outgoing one. Mirror it in RTL
        // so the pinch always sits on the physical side of the avatar/bubble.
        borderRadius: radius,
      );
    }
    return Container(
      constraints: BoxConstraints(maxWidth: width),
      clipBehavior: media ? Clip.antiAlias : Clip.none,
      padding: padding,
      decoration: decoration,
      child: child,
    );
  }

  Widget _content(
    BuildContext context,
    Color textColor,
    double maxWidth,
    bool outgoing,
  ) {
    final localizations = ChatKitLocalizations.of(context)!;
    switch (message.type) {
      case ChatMessageType.text:
        return _messageText(
          message.text ?? '',
          message.mentions,
          TextStyle(color: textColor, fontSize: 15, height: 24 / 15),
          outgoing: outgoing,
          maxWidth: maxWidth,
        );
      case ChatMessageType.image:
        return _ImageMessage(message: message);
      case ChatMessageType.audio:
        return _AudioBubble(
          attachment: message.attachment,
          color: textColor,
        );
      case ChatMessageType.video:
        return _VideoMessage(message: message);
      case ChatMessageType.file:
        return _FileMessage(message: message, maxWidth: maxWidth);
      case ChatMessageType.call:
        return _CallMessage(message: message, color: textColor);
      case ChatMessageType.sticker:
        return _StickerMessage(message: message, color: textColor);
      case ChatMessageType.mergedForward:
        return _MergedForwardMessage(message: message, maxWidth: maxWidth);
      case ChatMessageType.notification:
      case ChatMessageType.tip:
      case ChatMessageType.custom:
      case ChatMessageType.unknown:
        return Text(
          message.text?.isNotEmpty == true
              ? message.text!
              : localizations.otherMessage,
          style: TextStyle(color: textColor),
        );
    }
  }
}

/// Size of a media bubble, capped the way Figma/the domestic client do.
Size _mediaSize(int? width, int? height) {
  const maxWidth = 200.0;
  const maxHeight = 220.0;
  const minHeight = 60.0;
  if (width == null || height == null || width <= 0 || height <= 0) {
    return const Size(maxWidth, 150);
  }
  final ratio = width / height;
  var w = maxWidth;
  var h = w / ratio;
  if (h > maxHeight) {
    h = maxHeight;
    w = h * ratio;
  } else if (h < minHeight) {
    h = minHeight;
    w = h * ratio;
    if (w > maxWidth) w = maxWidth;
  }
  return Size(w, h);
}

Widget _brokenMedia(
  BuildContext context,
  Object error,
  StackTrace? stackTrace,
) {
  return const _MediaPlaceholder(icon: Icons.broken_image_outlined);
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: ChatTheme.incomingBubble,
      child: Center(
        child: Icon(icon, color: ChatTheme.secondaryText),
      ),
    );
  }
}

/// Figma image bubble: a bare rounded thumbnail without the blue chat bubble.
class _ImageMessage extends StatelessWidget {
  const _ImageMessage({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachment;
    final size = _mediaSize(attachment?.width, attachment?.height);
    final localPath = attachment?.localPath;
    final url = attachment?.url;
    Widget? image;
    if (localPath != null && localPath.isNotEmpty) {
      image = Image.file(
        File(localPath),
        width: size.width,
        height: size.height,
        fit: BoxFit.cover,
        errorBuilder: _brokenMedia,
      );
    } else if (url != null && url.isNotEmpty) {
      image = Image.network(
        url,
        width: size.width,
        height: size.height,
        fit: BoxFit.cover,
        errorBuilder: _brokenMedia,
      );
    }
    return SizedBox(
      width: size.width,
      height: size.height,
      child: image ??
          const _MediaPlaceholder(icon: Icons.image_not_supported_outlined),
    );
  }
}

/// Domestic video bubble: first-frame thumbnail, centred play button and a
/// duration badge in the bottom-right corner.
class _VideoMessage extends StatelessWidget {
  const _VideoMessage({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachment;
    final size = _mediaSize(attachment?.width, attachment?.height);
    final thumbUrl = _videoThumbUrl(attachment?.url);
    final duration = attachment?.duration ?? 0;
    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumbUrl != null)
            Image.network(
              thumbUrl,
              fit: BoxFit.cover,
              errorBuilder: _brokenMedia,
            )
          else
            const ColoredBox(color: Color(0xFF1F2937)),
          Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0x66000000),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          if (duration > 0)
            Positioned(
              right: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: const Color(0x99000000),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _formatAudioDuration(duration),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    height: 1.3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Domestic file bubble: a 32pt file-type glyph, the name and the size.
class _FileMessage extends StatelessWidget {
  const _FileMessage({required this.message, required this.maxWidth});

  final ChatMessage message;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final attachment = message.attachment;
    final name = attachment?.fileName;
    final cardWidth = (maxWidth - 20).clamp(160.0, 240.0).toDouble();
    return SizedBox(
      width: cardWidth,
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: ChatTheme.primary.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _fileIcon(name),
              size: 20,
              color: ChatTheme.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name != null && name.isNotEmpty ? name : localizations.file,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    color: ChatTheme.labelText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatFileSize(attachment?.size),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 10,
                    height: 14 / 10,
                    color: ChatTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Domestic call record bubble: the call icon plus its label.
class _CallMessage extends StatelessWidget {
  const _CallMessage({required this.message, required this.color});

  final ChatMessage message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final callType = message.attachment?.callType;
    final text = message.text?.trim();
    final label = text != null && text.isNotEmpty
        ? text
        : callType == 2
            ? localizations.videoCall
            : callType == 1
                ? localizations.voiceCall
                : localizations.callMessage;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          callType == 2 ? Icons.videocam_outlined : Icons.phone_outlined,
          color: color,
          size: 20,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, style: TextStyle(color: color)),
        ),
      ],
    );
  }
}

class _StickerMessage extends StatelessWidget {
  const _StickerMessage({required this.message, required this.color});

  final ChatMessage message;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final localPath = message.attachment?.localPath;
    final url = message.attachment?.url;
    Widget? image;
    if (localPath != null && localPath.isNotEmpty) {
      image = Image.file(
        File(localPath),
        width: 120,
        height: 120,
        fit: BoxFit.contain,
        errorBuilder: _brokenMedia,
      );
    } else if (url != null && url.isNotEmpty) {
      image = Image.network(
        url,
        width: 120,
        height: 120,
        fit: BoxFit.contain,
        errorBuilder: _brokenMedia,
      );
    }
    final localizations = ChatKitLocalizations.of(context)!;
    return image ??
        Text(
          message.text?.isNotEmpty == true
              ? message.text!
              : localizations.stickerMessage,
          style: TextStyle(color: color),
        );
  }
}

/// Domestic merged-forward card: title, forward count, divider and footer.
class _MergedForwardMessage extends StatelessWidget {
  const _MergedForwardMessage({
    required this.message,
    required this.maxWidth,
  });

  final ChatMessage message;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final parsed = ChatMergedForwardData.fromRaw(message.attachment?.raw);
    final count = parsed.messageIds.isNotEmpty
        ? parsed.messageIds.length
        : parsed.abstracts.length;
    final cardWidth = (maxWidth - 20).clamp(160.0, 240.0).toDouble();
    return SizedBox(
      width: cardWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.forward, size: 18, color: ChatTheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  localizations.forwardedMessages,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w500,
                    color: ChatTheme.labelText,
                  ),
                ),
              ),
            ],
          ),
          if (count > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                localizations.messageCount(count),
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  color: ChatTheme.secondaryText,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Divider(height: .5, color: ChatTheme.cardBorder),
          ),
          Text(
            localizations.chatHistory,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              color: ChatTheme.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

String? _videoThumbUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  return '$url${url.contains('?') ? '&' : '?'}vframe=1';
}

IconData _fileIcon(String? name) {
  final ext = name?.split('.').last.toLowerCase();
  switch (ext) {
    case 'jpg':
    case 'jpeg':
    case 'png':
    case 'gif':
    case 'webp':
    case 'heic':
      return Icons.image_outlined;
    case 'mp4':
    case 'mov':
    case 'avi':
    case 'mkv':
      return Icons.movie_outlined;
    case 'mp3':
    case 'wav':
    case 'aac':
    case 'm4a':
      return Icons.audiotrack_outlined;
    case 'pdf':
      return Icons.picture_as_pdf_outlined;
    case 'doc':
    case 'docx':
      return Icons.description_outlined;
    case 'xls':
    case 'xlsx':
      return Icons.table_chart_outlined;
    case 'ppt':
    case 'pptx':
      return Icons.slideshow_outlined;
    case 'zip':
    case 'rar':
    case '7z':
      return Icons.folder_zip_outlined;
    default:
      return Icons.insert_drive_file_outlined;
  }
}

String _formatFileSize(int? bytes) {
  final size = bytes ?? 0;
  if (size <= 0) return '';
  if (size < 1000) return '$size B';
  if (size < 1000 * 1000) return '${(size / 1000).toStringAsFixed(2)} KB';
  if (size < 1000 * 1000 * 1000) {
    return '${(size / 1000 / 1000).toStringAsFixed(2)} MB';
  }
  return '${(size / 1000 / 1000 / 1000).toStringAsFixed(2)} GB';
}

/// The quoted message shown inside a reply bubble.
///
/// Figma: a 2pt bar, an 8pt gap, then the sender name and the quoted content
/// on two 12pt lines with 4pt between them. Image and video quotes replace the
/// text brief with a 32pt thumbnail (`24087-13669` / `24129-23851`), and the
/// video thumbnail carries a white play glyph. NIM replies only carry
/// identifiers, so the quoted message is loaded and the sender name resolved
/// lazily.
class _ReplyQuote extends ConsumerWidget {
  const _ReplyQuote({
    required this.reply,
    required this.conversationId,
    required this.conversationType,
    required this.onDark,
  });

  final ChatReplyInfo reply;
  final String conversationId;
  final String? conversationType;

  /// Whether the quote sits on a dark (blue outgoing) bubble.
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ChatKitLocalizations.of(context)!;
    final lookup = ChatReplyLookup(
      conversationId: conversationId,
      messageId: reply.messageId,
      senderId: reply.senderId,
      isGroup: conversationIsTeam(conversationId, conversationType),
    );
    final preview = ref.watch(chatReplyPreviewProvider(lookup));
    final data = preview.valueOrNull;
    final quoted = data?.quoted;
    final isSelf = data?.isSelf ?? false;
    final color = (onDark ? ChatTheme.outgoingText : ChatTheme.incomingText)
        .withValues(alpha: .7);
    final name = isSelf
        ? localizations.me
        : _firstNonBlankReply([
            data?.displayName,
            reply.senderName,
            reply.senderId,
          ]);
    // While the lookup is in flight keep the local hint (if any); otherwise the
    // second line is the quoted content or its type brief.
    final summary = quoted != null
        ? _messageSummary(quoted, localizations)
        : preview.isLoading
            ? reply.summary
            : localizations.messageUnavailable;
    final media = quoted != null &&
        !quoted.revoked &&
        (quoted.type == ChatMessageType.image ||
            quoted.type == ChatMessageType.video);
    final style = TextStyle(
      color: color,
      fontSize: 12,
      height: 16 / 12,
    );
    return Padding(
      // Figma: quote block padding is 4pt vertical and 2pt horizontal.
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 2,
            // A media quote is name (16) + 4 gap + 32 thumbnail tall.
            height: media ? 52 : 28,
            decoration: BoxDecoration(
              color: onDark ? ChatTheme.outgoingText : ChatTheme.incomingText,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.endsWith(':') ? name : '$name:',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
                const SizedBox(height: 4),
                if (media)
                  _ReplyMediaThumbnail(message: quoted)
                else
                  Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The 32pt gallery thumbnail shown for an image or video quote.
class _ReplyMediaThumbnail extends StatelessWidget {
  const _ReplyMediaThumbnail({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachment;
    final isVideo = message.type == ChatMessageType.video;
    final localPath = attachment?.localPath;
    final url = isVideo ? _videoThumbUrl(attachment?.url) : attachment?.url;
    Widget? image;
    if (!isVideo && localPath != null && localPath.isNotEmpty) {
      image = Image.file(
        File(localPath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _placeholder(isVideo: isVideo),
      );
    } else if (url != null && url.isNotEmpty) {
      image = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _placeholder(isVideo: isVideo),
      );
    }
    return Container(
      key: ValueKey(
        isVideo ? 'chat-reply-video-thumbnail' : 'chat-reply-image-thumbnail',
      ),
      width: 32,
      height: 32,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color:
            isVideo ? const Color(0xFF1F2937) : ChatTheme.thumbnailPlaceholder,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(color: Color(0x1F000000), blurRadius: 4),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: ChatTheme.replyBarBorder),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          image ?? _placeholder(isVideo: isVideo),
          if (isVideo)
            Center(
              child: SvgPicture.asset(
                'assets/icons/chat_reply_play.svg',
                package: 'chatkit',
                key: const ValueKey('chat-reply-video-play'),
                width: 9,
                height: 12,
              ),
            ),
        ],
      ),
    );
  }
}

Widget _placeholder({required bool isVideo}) {
  if (isVideo) return const SizedBox.expand();
  return Center(
    child: Icon(
      Icons.image_not_supported_outlined,
      size: 16,
      color: ChatTheme.secondaryText,
    ),
  );
}

String _firstNonBlankReply(List<String?> values) {
  for (final value in values) {
    if (value != null && value.trim().isNotEmpty) return value.trim();
  }
  return '';
}

BorderRadius _bubbleBorderRadius(BuildContext context, bool outgoing) {
  final rtl = Directionality.of(context) == ui.TextDirection.rtl;
  // Incoming bubbles anchor at the start, outgoing ones at the end.
  final sharpLeft = outgoing ? rtl : !rtl;
  final sharpTop = !outgoing;
  final radius = Radius.circular(ChatTheme.bubbleRadius);
  const sharp = Radius.circular(4);
  return BorderRadius.only(
    topLeft: sharpTop && sharpLeft ? sharp : radius,
    topRight: sharpTop && !sharpLeft ? sharp : radius,
    bottomLeft: !sharpTop && sharpLeft ? sharp : radius,
    bottomRight: !sharpTop && !sharpLeft ? sharp : radius,
  );
}

Widget _highlightedText(String text, TextStyle style,
    {required bool outgoing}) {
  return Text.rich(
    TextSpan(
      style: style,
      children: _linkSpans(text, ChatTheme.linkText(outgoing: outgoing)),
    ),
  );
}

/// A text bubble with @-mention chips inline.
///
/// Figma `23808-11278` / `23808-11706`: the mention sits in a 4pt-padded,
/// 8pt-rounded chip; an outgoing chip is a darker blue on the bubble and an
/// incoming chip is a light blue with dark-blue text.
Widget _messageText(
  String text,
  List<ChatMessageMention> mentions,
  TextStyle style, {
  required bool outgoing,
  required double maxWidth,
}) {
  if (mentions.isEmpty) {
    return _highlightedText(text, style, outgoing: outgoing);
  }
  final chipColor =
      outgoing ? ChatTheme.mentionChipOutgoing : ChatTheme.mentionChipIncoming;
  final chipTextColor =
      outgoing ? ChatTheme.outgoingText : ChatTheme.mentionChipIncomingText;
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final mention in mentions) {
    if (mention.start < cursor ||
        mention.end <= mention.start ||
        mention.end > text.length) {
      continue;
    }
    if (mention.start > cursor) {
      spans.addAll(
        _linkSpans(
          text.substring(cursor, mention.start),
          ChatTheme.linkText(outgoing: outgoing),
        ),
      );
    }
    spans.add(
      WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          constraints: BoxConstraints(maxWidth: maxWidth - 24),
          decoration: BoxDecoration(
            color: chipColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            mention.text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(color: chipTextColor),
          ),
        ),
      ),
    );
    cursor = mention.end;
  }
  if (cursor < text.length) {
    spans.addAll(
      _linkSpans(
        text.substring(cursor),
        ChatTheme.linkText(outgoing: outgoing),
      ),
    );
  }
  return Text.rich(TextSpan(style: style, children: spans));
}

List<InlineSpan> _linkSpans(String text, Color linkColor) {
  final pattern = RegExp(
    r'(https?:\/\/\S+|[\w.+-]+@[\w-]+\.[\w.]+|\+?\d[\d\s-]{6,})',
  );
  final spans = <InlineSpan>[];
  var start = 0;
  for (final match in pattern.allMatches(text)) {
    if (match.start > start) {
      spans.add(TextSpan(text: text.substring(start, match.start)));
    }
    spans.add(
      TextSpan(
        text: match.group(0),
        style: TextStyle(
          color: linkColor,
          decoration: TextDecoration.underline,
        ),
      ),
    );
    start = match.end;
  }
  if (start < text.length) {
    spans.add(TextSpan(text: text.substring(start)));
  }
  return spans;
}

class _AudioBubble extends StatefulWidget {
  const _AudioBubble({required this.attachment, required this.color});

  final ChatAttachment? attachment;
  final Color color;

  @override
  State<_AudioBubble> createState() => _AudioBubbleState();
}

class _AudioBubbleState extends State<_AudioBubble> {
  final _player = AudioPlayer();
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _stateSub;
  bool _playing = false;
  double _progress = 0;
  int _positionMs = 0;

  @override
  void dispose() {
    _positionSub?.cancel();
    _stateSub?.cancel();
    _player.dispose();
    super.dispose();
  }

  /// Remaining time while a take is mid-playback, otherwise the full length.
  int _labelMs(int duration) => voiceLabelMs(
        durationMs: duration,
        positionMs: _positionMs,
        progress: _progress,
      );

  Future<void> _toggle() async {
    if (_playing) {
      try {
        await _player.pause();
      } catch (_) {
        // The source may already be gone; the glyph must still reset.
      }
      _positionSub?.cancel();
      _positionSub = null;
      if (mounted) setState(() => _playing = false);
      return;
    }
    final path = widget.attachment?.localPath;
    final url = widget.attachment?.url;
    // Flip the glyph immediately; a slow or missing source must not leave the
    // play triangle on screen while nothing happens.
    setState(() => _playing = true);
    try {
      if (path != null && await File(path).exists()) {
        await _player.setFilePath(path);
      } else if (url != null && url.isNotEmpty) {
        await _player.setUrl(url);
      } else if (path != null) {
        await _player.setFilePath(path);
      } else {
        if (mounted) setState(() => _playing = false);
        return;
      }
      _positionSub?.cancel();
      _positionSub = _player.positionStream.listen((position) {
        final total = _player.duration;
        if (!mounted) return;
        setState(() {
          _positionMs = position.inMilliseconds;
          if (total != null && total.inMilliseconds > 0) {
            _progress = (position.inMilliseconds / total.inMilliseconds)
                .clamp(0.0, 1.0);
          }
        });
      });
      _stateSub?.cancel();
      _stateSub = _player.playerStateStream.listen((state) {
        if (!mounted) return;
        if (state.processingState == ProcessingState.completed) {
          setState(() {
            _playing = false;
            _progress = 1;
            _positionMs = 0;
          });
        }
      });
      await _player.play();
    } catch (_) {
      if (mounted) {
        setState(() {
          _playing = false;
          _progress = 0;
          _positionMs = 0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = widget.attachment?.duration ?? 0;
    final width = voiceBubbleWidth(
      durationMs: duration,
      screenWidth: MediaQuery.sizeOf(context).width,
    );
    final levels = AudioWaveforms.lookup(widget.attachment?.localPath) ??
        AudioWaveforms.fallback(duration);
    // The bubble contributes 12pt horizontal / 8pt vertical padding, so the
    // content is 48 - 16 = 32pt tall, matching the Figma frame.
    return SizedBox(
      width: width - 24,
      height: 32,
      child: InkWell(
        onTap: _toggle,
        child: Row(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: Center(
                child: AudioGlyph(playing: _playing, color: widget.color),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AudioWaveform(
                levels: levels,
                color: widget.color,
                progress: _progress,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 40,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _formatAudioDuration(_labelMs(duration)),
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: widget.color,
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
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

String _formatAudioDuration(int milliseconds) {
  final totalSeconds = (milliseconds / 1000).ceil();
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Domestic avatar palette (`netease_common_ui` `Avatar`): the fallback circle
/// colour is picked from the account id hash.
const _domesticAvatarColors = <Color>[
  Color(0xFF60CFA7),
  Color(0xFF53C3F3),
  Color(0xFF537FF4),
  Color(0xFF854FE2),
  Color(0xFFBE65D9),
  Color(0xFFE9749D),
  Color(0xFFF9B751),
];

/// Domestic avatar fallback text: the last two characters of the account name.
String _domesticAvatarInitials(String label) {
  final trimmed = label.trim();
  if (trimmed.isEmpty) return '?';
  final runes = trimmed.runes.toList(growable: false);
  final start = runes.length > 2 ? runes.length - 2 : 0;
  return String.fromCharCodes(runes.sublist(start));
}

Color _domesticAvatarColor(String accountId) {
  final hash = accountId.isEmpty ? 0 : accountId.hashCode;
  return _domesticAvatarColors[hash.abs() % _domesticAvatarColors.length];
}
