part of 'chat_page.dart';

List<double> _headerGlassStops(double statusBar, double header) {
  final total = statusBar + header;
  if (total <= 0) return const [.5, .65, .95];
  final base = statusBar / total;
  final span = 1 - base;
  return [base + .5 * span, base + .65 * span, base + .95 * span];
}

/// Height of the reply preview above the composer.
///
/// Figma fixes it at 40pt for two 16pt lines plus 4pt vertical padding; the
/// height grows when the system text scale makes those lines taller so the
/// two-line column never overflows.
double _replyBarHeight(BuildContext context) {
  final lineHeight = MediaQuery.textScalerOf(context).scale(16);
  final needed = (8 + lineHeight * 2).ceilToDouble();
  return needed > ChatTheme.replyBarHeight ? needed : ChatTheme.replyBarHeight;
}

class _ChatHeaderData {
  const _ChatHeaderData(
    this.title,
    this.avatarUrl, {
    String? avatarLabel,
    this.memberCount,
  }) : avatarLabel = avatarLabel ?? title;

  /// What the title shows: remark > name > account id for a direct chat,
  /// team name > team id for a group.
  final String title;

  /// What a missing avatar falls back to: name > account id.
  final String avatarLabel;

  final String? avatarUrl;

  /// Group member count shown under the group name (Figma "12 members").
  /// Null for a direct chat.
  final int? memberCount;
}

/// Selection-mode header matching Figma `23980-20503`.
///
/// The title is centered in the full screen width instead of being pushed to
/// the right by a leading slot. The circular back button exits selection mode.
class _SelectionHeader extends StatelessWidget {
  const _SelectionHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ChatTheme.headerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FigmaCircleButton(
              key: const ValueKey('chat-header-back'),
              asset: 'chat_back.svg',
              onPressed: onBack,
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 56, end: 56),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ChatTheme.incomingText,
                fontSize: 15,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimeSeparator extends StatelessWidget {
  const _TimeSeparator({required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Text(
        formatChatTimestamp(time),
        style: TextStyle(
          color: ChatTheme.secondaryText,
          fontSize: 12,
          height: 16 / 12,
        ),
      ),
    );
  }
}

class _ReplyBar extends ConsumerWidget {
  const _ReplyBar({
    required this.message,
    required this.onCancel,
    this.peerTitle,
  });

  final ChatMessage message;
  final VoidCallback onCancel;

  /// Header-style name for a direct chat; null in groups.
  final String? peerTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ChatKitLocalizations.of(context)!;
    final lookup = ChatReplyLookup(
      conversationId: message.conversationId,
      messageId: message.id,
      senderId: message.senderId,
      isGroup: conversationIsTeam(message.conversationId, null),
    );
    // A direct chat already has the header name; only a group needs to resolve
    // the member nickname at the start side of the reply bar.
    final preview = peerTitle == null
        ? ref.watch(chatReplyPreviewProvider(lookup)).valueOrNull
        : null;
    // Quoting one of my own messages must not label it with the peer name that
    // the direct-chat header resolved. A group uses the same resolved nickname
    // as the sent quote, instead of the raw account id.
    final sender = message.isOutgoing
        ? localizations.me
        : (peerTitle ??
            (preview != null && preview.displayName.isNotEmpty
                ? preview.displayName
                : (message.senderName?.isNotEmpty == true
                    ? message.senderName!
                    : message.senderId)));
    final style = TextStyle(
      fontSize: 12,
      height: 16 / 12,
      color: ChatTheme.labelText,
    );
    return SizedBox(
      key: const ValueKey('chat-reply-bar'),
      height: _replyBarHeight(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          localizations.replyingTo(sender),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                        Text(
                          _messageSummary(message, localizations),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onCancel,
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/act_panel_toggle.svg',
                          package: 'chatkit',
                          width: 18,
                          height: 18,
                          colorFilter: ColorFilter.mode(
                            ChatTheme.incomingText,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Container(
              height: 1,
              color: ChatTheme.replyBarBorder,
            ),
          ),
        ],
      ),
    );
  }
}

/// Text for a quoted message: the body for text, a short type brief otherwise.
///
/// Mirrors the domestic `getMessageBrief`: media and call records show the
/// localized type instead of the raw attachment text, and a recalled quote is
/// called out explicitly.
String _messageSummary(
  ChatMessage message,
  ChatKitLocalizations localizations,
) {
  if (message.revoked) {
    return localizations.messageRecalled;
  }
  final text = message.text?.trim();
  switch (message.type) {
    case ChatMessageType.text:
    case ChatMessageType.notification:
    case ChatMessageType.tip:
      return text != null && text.isNotEmpty
          ? text
          : localizations.otherMessage;
    case ChatMessageType.image:
      return localizations.imageMessage;
    case ChatMessageType.audio:
      return localizations.voiceMessage;
    case ChatMessageType.video:
      return localizations.video;
    case ChatMessageType.file:
      return localizations.file;
    case ChatMessageType.call:
      // NIM call records use 1 for voice and 2 for video.
      switch (message.attachment?.callType) {
        case 1:
          return localizations.voiceCall;
        case 2:
          return localizations.videoCall;
        default:
          return localizations.callMessage;
      }
    case ChatMessageType.sticker:
      return localizations.stickerMessage;
    case ChatMessageType.mergedForward:
      return localizations.forwardedMessages;
    case ChatMessageType.custom:
    case ChatMessageType.unknown:
      return text != null && text.isNotEmpty
          ? text
          : localizations.otherMessage;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.localizations});

  final ChatKitLocalizations localizations;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        localizations.noMessages,
        style: TextStyle(color: ChatTheme.secondaryText),
      ),
    );
  }
}

class _SelectionToolbar extends StatelessWidget {
  const _SelectionToolbar({
    required this.bottomPadding,
    required this.deleteEnabled,
    required this.onMergeForward,
    required this.onForwardOneByOne,
    required this.onDelete,
  });

  final double bottomPadding;
  final bool deleteEnabled;
  final VoidCallback onMergeForward;
  final VoidCallback onForwardOneByOne;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Container(
      key: const ValueKey('chat-selection-toolbar'),
      color: ChatTheme.selectionBarBackground,
      padding: EdgeInsets.fromLTRB(
        20,
        ChatTheme.selectionBarTopPadding,
        20,
        bottomPadding,
      ),
      child: SizedBox(
        height: ChatTheme.selectionBarContentHeight,
        child: Row(
          children: [
            Expanded(
              child: _SelectionToolbarAction(
                key: const ValueKey('chat-selection-forward'),
                asset: 'chat_selection_forward.svg',
                label: localizations.forwardOneByOne,
                onPressed: onForwardOneByOne,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SelectionToolbarAction(
                key: const ValueKey('chat-selection-merge-forward'),
                asset: 'chat_selection_merge.svg',
                label: localizations.mergeForward,
                onPressed: onMergeForward,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SelectionToolbarAction(
                key: const ValueKey('chat-selection-delete'),
                asset: 'chat_selection_delete.svg',
                label: localizations.delete,
                onPressed: onDelete,
                enabled: deleteEnabled,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectionToolbarAction extends StatelessWidget {
  const _SelectionToolbarAction({
    super.key,
    required this.asset,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  final String asset;
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Opacity(
        opacity: enabled ? 1 : .32,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            customBorder: const StadiumBorder(),
            child: SizedBox(
              height: ChatTheme.selectionBarContentHeight,
              child: Center(
                child: SvgPicture.asset(
                  'assets/icons/$asset',
                  package: 'chatkit',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    ChatTheme.incomingText,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
