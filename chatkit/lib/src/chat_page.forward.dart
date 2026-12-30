part of 'chat_page.dart';

/// Displays a merged-forward message's source messages.
///
/// Figma `24129-24604`: the page is a read-only conversation with the source
/// session name centered in the header and the forwarded messages rendered as
/// incoming bubbles (sender avatar, name and bubble), not as a plain list.
class ChatForwardDetailPage extends ConsumerStatefulWidget {
  /// Creates the merged-forward detail page.
  const ChatForwardDetailPage({
    super.key,
    required this.messageIds,
    this.messageId,
    this.payload,
  });

  /// Legacy merged-forward payloads may contain the source message IDs.
  final List<String> messageIds;

  /// The ID of the merged-forward message in the current conversation.
  ///
  /// New callers pass this instead of putting the complete domestic payload in
  /// the URL. The detail page loads the message and then downloads the merged
  /// file, so large payloads do not hit route/query-string length limits.
  final String? messageId;

  /// Kept for backwards compatibility with callers that already pass a raw
  /// payload or that render a detail page from an external payload.
  final String? payload;

  @override
  ConsumerState<ChatForwardDetailPage> createState() =>
      _ChatForwardDetailPageState();
}

class _ChatForwardDetailPageState extends ConsumerState<ChatForwardDetailPage> {
  late final Future<_MergedForwardDetails> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _loadMergedForwardDetails(
      ref.read(chatMessageRepositoryProvider),
      widget.messageIds,
      widget.payload,
      sourceMessageId: widget.messageId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return FutureBuilder<_MergedForwardDetails>(
      future: _detailsFuture,
      builder: (context, snapshot) {
        final details = snapshot.data;
        final sourceName = details?.parsed.sourceName?.trim() ?? '';
        return Scaffold(
          backgroundColor: ChatTheme.background,
          appBar: _ForwardDetailHeader(
            title: sourceName.isNotEmpty
                ? sourceName
                : localizations.forwardedMessages,
            onBack: () {
              if (context.canPop()) {
                context.pop();
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
          body: _forwardDetailBody(
            snapshot,
            localizations,
          ),
        );
      },
    );
  }

  Widget _forwardDetailBody(
    AsyncSnapshot<_MergedForwardDetails> snapshot,
    ChatKitLocalizations localizations,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }
    if (snapshot.hasError) {
      return Center(child: Text(localizations.loadFailed));
    }
    final details = snapshot.data ?? const _MergedForwardDetails.empty();
    final messages = details.messages;
    if (messages.isNotEmpty) {
      return _ForwardMessageList(messages: messages);
    }
    if (details.parsed.abstracts.isNotEmpty) {
      return _MergedForwardAbstractList(
        abstracts: details.parsed.abstracts,
        emptyLabel: localizations.noMessages,
      );
    }
    return Center(child: Text(localizations.noMessages));
  }
}

class _ForwardDetailHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const _ForwardDetailHeader({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(ChatTheme.headerHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: ChatTheme.headerHeight,
      backgroundColor: ChatTheme.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: SizedBox(
        height: ChatTheme.headerHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FigmaCircleButton(
                key: const ValueKey('chat-forward-back'),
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
                  fontSize: 17,
                  height: 24 / 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ForwardMessageList extends StatelessWidget {
  const _ForwardMessageList({required this.messages});

  final List<ChatMessage> messages;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var index = 0; index < messages.length; index++) {
      final message = messages[index];
      final older = index > 0 ? messages[index - 1] : null;
      // Figma only inserts a timestamp between source messages with a gap;
      // the first entry does not get a separator.
      final showTime = older != null &&
          message.timestamp.difference(older.timestamp).inMilliseconds >
              chatTimeSeparatorGap.inMilliseconds;
      if (showTime) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ForwardTimeSeparator(time: message.timestamp),
          ),
        );
      }
      final showSender = _isSystemMessage(message)
          ? false
          : older == null ||
              showTime ||
              older.senderId != message.senderId ||
              _isSystemMessage(older);
      if (_isSystemMessage(message)) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              message.text ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ChatTheme.secondaryText,
                fontSize: 12,
                height: 16 / 12,
              ),
            ),
          ),
        );
        continue;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ForwardedMessageRow(
            message: message,
            showSender: showSender,
          ),
        ),
      );
    }
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        children: children,
      ),
    );
  }
}

class _ForwardedMessageRow extends StatelessWidget {
  const _ForwardedMessageRow({
    required this.message,
    required this.showSender,
  });

  final ChatMessage message;
  final bool showSender;

  @override
  Widget build(BuildContext context) {
    final senderName = message.senderName?.trim().isNotEmpty == true
        ? message.senderName!.trim()
        : message.senderId;
    return Padding(
      // Figma message component: 4pt leading, 24pt trailing inset.
      padding: const EdgeInsetsDirectional.only(start: 4, end: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showSender)
            ChatAvatar(
              title: senderName,
              avatarUrl: message.senderAvatar,
              size: 32,
              initials: initialsOf(senderName),
              backgroundColor: _domesticAvatarColor(message.senderId),
            )
          else
            const SizedBox(width: 32),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showSender) ...[
                  SizedBox(
                    height: 20,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ChatTheme.labelText,
                          fontSize: 13,
                          height: 20 / 13,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                _Bubble(
                  message: message,
                  conversationType: null,
                  forceIncoming: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ForwardTimeSeparator extends StatelessWidget {
  const _ForwardTimeSeparator({required this.time});

  final DateTime time;

  @override
  Widget build(BuildContext context) {
    return Center(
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

class _MergedForwardDetails {
  const _MergedForwardDetails({required this.parsed, required this.messages});

  const _MergedForwardDetails.empty()
      : parsed = const ChatMergedForwardData(),
        messages = const <ChatMessage>[];

  final ChatMergedForwardData parsed;
  final List<ChatMessage> messages;
}

Future<_MergedForwardDetails> _loadMergedForwardDetails(
  ChatMessageRepository repository,
  List<String> ids,
  String? payload, {
  String? sourceMessageId,
}) async {
  var rawPayload = payload;
  if ((rawPayload == null || rawPayload.isEmpty) &&
      sourceMessageId != null &&
      sourceMessageId.isNotEmpty) {
    final source = await repository.loadMessage(sourceMessageId);
    rawPayload = source?.attachment?.raw;
  }

  final parsed = ChatMergedForwardData.fromRaw(rawPayload);
  final resolvedIds = ids.isNotEmpty ? ids : parsed.messageIds;
  if (resolvedIds.isNotEmpty) {
    final loaded = await Future.wait(
      resolvedIds.map(repository.loadMessage),
    );
    return _MergedForwardDetails(
      parsed: parsed,
      messages: loaded.whereType<ChatMessage>().toList(growable: false),
    );
  }
  if (rawPayload == null || rawPayload.isEmpty) {
    return _MergedForwardDetails(parsed: parsed, messages: const []);
  }
  if (repository case final ChatMergedForwardRepository mergedRepository) {
    final messages = await mergedRepository.loadMergedMessages(rawPayload);
    return _MergedForwardDetails(parsed: parsed, messages: messages);
  }
  return _MergedForwardDetails(parsed: parsed, messages: const []);
}

class _MergedForwardAbstractList extends StatelessWidget {
  const _MergedForwardAbstractList({
    required this.abstracts,
    required this.emptyLabel,
  });

  final List<ChatMergedForwardAbstract> abstracts;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    if (abstracts.isEmpty) {
      return Center(child: Text(emptyLabel));
    }
    return SafeArea(
      top: false,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        itemCount: abstracts.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _ForwardedAbstractRow(item: abstracts[index]),
      ),
    );
  }
}

class _ForwardedAbstractRow extends StatelessWidget {
  const _ForwardedAbstractRow({required this.item});

  final ChatMergedForwardAbstract item;

  @override
  Widget build(BuildContext context) {
    final senderName = item.senderName.trim().isNotEmpty
        ? item.senderName.trim()
        : (item.accountId ?? '?');
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, end: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChatAvatar(
            title: senderName,
            avatarUrl: null,
            size: 32,
            initials: initialsOf(senderName),
            backgroundColor: _domesticAvatarColor(
              item.accountId ?? item.senderName,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 20,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      senderName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ChatTheme.labelText,
                        fontSize: 13,
                        height: 20 / 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: ChatTheme.incomingBubble,
                    borderRadius: _bubbleBorderRadius(context, false),
                  ),
                  child: Text(
                    item.content,
                    style: TextStyle(
                      color: ChatTheme.incomingText,
                      fontSize: 15,
                      height: 24 / 15,
                    ),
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
