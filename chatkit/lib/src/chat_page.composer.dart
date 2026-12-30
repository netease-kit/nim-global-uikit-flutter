part of 'chat_page.dart';

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.onSend,
    required this.onMore,
    required this.onCamera,
    required this.onVoiceStart,
    required this.onVoiceEnd,
    required this.onVoiceTap,
    required this.onVoiceMove,
    required this.recording,
    required this.cancelRecording,
    required this.hint,
    required this.muted,
    required this.onEmoji,
    required this.safeBottom,
    required this.focusNode,
    required this.moreOpen,
    this.replyBar,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onMore;
  final VoidCallback onCamera;
  final VoidCallback onVoiceStart;
  final VoidCallback onVoiceEnd;
  final VoidCallback onVoiceTap;
  final ValueChanged<double> onVoiceMove;
  final bool recording;
  final bool cancelRecording;
  final String hint;
  final bool muted;
  final VoidCallback onEmoji;

  /// Bottom safe-area inset, resolved by the page so it follows the keyboard.
  final double safeBottom;

  final FocusNode focusNode;
  final bool moreOpen;

  /// The reply preview, drawn on the same glass surface as the composer.
  final Widget? replyBar;

  @override
  Widget build(BuildContext context) {
    final background = ChatTheme.background;
    final reply = replyBar;
    return GlassBar(
      // Figma: linear-gradient(0deg, #FFF 0%, #FFF 46%, rgba(255,255,255,.6)
      // 74%, rgba(255,255,255,0) 93%) with a 4px background blur.
      colors: [
        background,
        background,
        background.withValues(alpha: .6),
        background.withValues(alpha: 0),
      ],
      stops: const [0, .46, .74, .93],
      sigma: ChatTheme.barBlurSigma,
      opaqueAtBottom: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reply != null) ...[
            reply,
            const SizedBox(height: ChatTheme.replyBarGap),
          ],
          Padding(
            padding: EdgeInsets.only(
              left: 12,
              right: 12,
              bottom: safeBottom + ChatTheme.composerBottomGap,
            ),
            child: _buildPill(context),
          ),
        ],
      ),
    );
  }

  /// One glass pill holding every control, matching the Figma component.
  Widget _buildPill(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(ChatTheme.bubbleRadius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(
          sigmaX: ChatTheme.composerBlurSigma,
          sigmaY: ChatTheme.composerBlurSigma,
        ),
        child: Container(
          constraints: const BoxConstraints(
            minHeight: ChatTheme.composerHeight,
          ),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: ChatTheme.composerFill,
            borderRadius: BorderRadius.circular(ChatTheme.bubbleRadius),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _ComposerSvgButton(
                asset: 'chat_emoji.svg',
                onPressed: muted ? null : onEmoji,
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('chat-composer-input'),
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  textAlignVertical: TextAlignVertical.center,
                  enabled: !muted,
                  onSubmitted: muted ? null : (_) => onSend(),
                  style: TextStyle(
                    fontSize: 14,
                    color: muted
                        ? ChatTheme.secondaryText
                        : ChatTheme.incomingText,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: ChatTheme.secondaryText,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) {
                  if (value.text.trim().isNotEmpty) {
                    return _SendButton(onPressed: muted ? null : onSend);
                  }
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ComposerSvgButton(
                        asset: 'chat_camera.svg',
                        onPressed: muted ? null : onCamera,
                      ),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: muted ? null : onVoiceTap,
                        onLongPressStart: muted ? null : (_) => onVoiceStart(),
                        onLongPressMoveUpdate: muted
                            ? null
                            : (details) =>
                                onVoiceMove(details.localPosition.dy),
                        onLongPressEnd: muted ? null : (_) => onVoiceEnd(),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Center(
                            child: recording
                                ? Icon(
                                    Icons.stop_circle,
                                    size: 22,
                                    color: cancelRecording
                                        ? Colors.orange
                                        : ChatTheme.danger,
                                  )
                                : SvgPicture.asset(
                                    'assets/icons/chat_mic.svg',
                                    package: 'chatkit',
                                    width: 24,
                                    height: 24,
                                    colorFilter: ColorFilter.mode(
                                      muted
                                          ? ChatTheme.secondaryText
                                          : ChatTheme.incomingText,
                                      BlendMode.srcIn,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      _ComposerSvgButton(
                        asset:
                            moreOpen ? 'chat_more_close.svg' : 'chat_add.svg',
                        onPressed: muted ? null : onMore,
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma `23535-9787`: the inline more panel above the safe area. It keeps the
/// composer visible and replaces the plus button with a close glyph.
class _MorePanel extends StatelessWidget {
  const _MorePanel({
    required this.safeBottom,
    required this.onAlbum,
    required this.onFile,
  });

  final double safeBottom;
  final VoidCallback onAlbum;
  final VoidCallback onFile;

  static const _top = 20.0;
  static const _tileExtent = 64.0;
  static const _labelGap = 8.0;
  static const _labelHeight = 16.0;

  static double _bottom(double safeBottom) => safeBottom > 40 ? safeBottom : 40;

  /// Height reserved by the message list for this panel, including the
  /// bottom inset it paints itself.
  static double heightFor(double safeBottom) =>
      _top + _tileExtent + _labelGap + _labelHeight + _bottom(safeBottom);

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: ChatTheme.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(24, _top, 24, _bottom(safeBottom)),
      child: Wrap(
        spacing: 32,
        runSpacing: 20,
        children: [
          _MoreTile(
            key: const ValueKey('chat-more-album'),
            asset: 'chat_more_album.svg',
            label: localizations.photo,
            onPressed: onAlbum,
          ),
          _MoreTile(
            key: const ValueKey('chat-more-file'),
            asset: 'chat_more_file.svg',
            label: localizations.file,
            onPressed: onFile,
          ),
        ],
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    super.key,
    required this.asset,
    required this.label,
    required this.onPressed,
  });

  final String asset;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: SizedBox(
        width: _MorePanel._tileExtent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _MorePanel._tileExtent,
              height: _MorePanel._tileExtent,
              decoration: BoxDecoration(
                color: ChatTheme.inputBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: SvgPicture.asset(
                'assets/icons/$asset',
                package: 'chatkit',
                width: 36,
                height: 36,
                colorFilter: ColorFilter.mode(
                  ChatTheme.incomingText,
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(height: _MorePanel._labelGap),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: ChatTheme.incomingText,
                fontSize: 12,
                height: _MorePanel._labelHeight / 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page of emoji, sent as plain Unicode so every platform renders its own
/// artwork. No categories, no search, no recents.
final _kEmojiPalette = <String>[
  '😀',
  '😃',
  '😄',
  '😁',
  '😆',
  '😅',
  '🤣',
  '😂',
  '🙂',
  '🙃',
  '😉',
  '😊',
  '😇',
  '🥰',
  '😍',
  '🤩',
  '😘',
  '😗',
  '😚',
  '😙',
  '🥲',
  '😋',
  '😛',
  '😜',
  '🤪',
  '😝',
  '🤑',
  '🤗',
  '🤭',
  '🤫',
  '🤔',
  '🤐',
  '🤨',
  '😐',
  '😑',
  '😶',
  '😏',
  '😒',
  '🙄',
  '😬',
  '🤥',
  '😌',
  '😔',
  '😪',
  '🤤',
  '😴',
  '😷',
  '🤒',
  '🤕',
  '🤢',
  '🤮',
  '🤧',
  '🥵',
  '🥶',
  '🥴',
  '😵',
  '🤯',
  '🤠',
  '🥳',
  '🥸',
  '😎',
  '🤓',
  '🧐',
  '😕',
  '😟',
  '🙁',
  '😮',
  '😯',
  '😲',
  '😳',
  '🥺',
  '😦',
  '😧',
  '😨',
  '😰',
  '😥',
  '😢',
  '😭',
  '😱',
  '😖',
  '😣',
  '😞',
  '😓',
  '😩',
  '😫',
  '🥱',
  '😤',
  '😡',
  '😠',
  '🤬',
  '👋',
  '🤚',
  '🖐️',
  '✋',
  '🖖',
  '👌',
  '🤌',
  '🤏',
  '✌️',
  '🤞',
  '🤟',
  '🤘',
  '🤙',
  '👈',
  '👉',
  '👆',
  '👇',
  '☝️',
  '👍',
  '👎',
  '✊',
  '👊',
  '🤛',
  '🤜',
  '👏',
  '🙌',
  '🫶',
  '👐',
  '🤲',
  '🤝',
  '🙏',
  '💪',
  '❤️',
  '🧡',
  '💛',
  '💚',
  '💙',
  '💜',
  '🖤',
  '🤍',
  '💔',
  '❣️',
  '💕',
  '💞',
  '💓',
  '💗',
  '💖',
  '💘',
  '💝',
  '✨',
  '🌟',
  '⭐',
  '🔥',
  '💯',
  '🎉',
  '🎊',
  '💐',
  '🌸',
  '🌹',
  '🌈',
];

/// The single-page emoji panel that takes the keyboard's place.
class _EmojiPanel extends StatelessWidget {
  const _EmojiPanel({
    required this.onSelected,
    required this.onBackspace,
    required this.onClose,
    required this.safeBottom,
  });

  final ValueChanged<String> onSelected;
  final VoidCallback onBackspace;
  final VoidCallback onClose;
  final double safeBottom;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ChatTheme.emojiPanelBackground,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(ChatTheme.bubbleRadius),
        ),
      ),
      padding: EdgeInsets.only(bottom: safeBottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 288,
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 12,
              ),
              itemCount: _kEmojiPalette.length,
              itemBuilder: (context, index) {
                final emoji = _kEmojiPalette[index];
                return Semantics(
                  button: true,
                  label: emoji,
                  child: InkResponse(
                    onTap: () => onSelected(emoji),
                    radius: 22,
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 30)),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 56,
            child: Row(
              children: [
                const SizedBox(width: 8),
                _EmojiToolButton(
                  icon: Icons.keyboard_outlined,
                  label: 'Keyboard',
                  onPressed: onClose,
                ),
                const Spacer(),
                _EmojiToolButton(
                  icon: Icons.backspace_outlined,
                  label: 'Backspace',
                  onPressed: onBackspace,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmojiToolButton extends StatelessWidget {
  const _EmojiToolButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        width: 44,
        height: 44,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Center(
            child: Icon(icon, size: 22, color: ChatTheme.incomingText),
          ),
        ),
      ),
    );
  }
}

class _ComposerSvgButton extends StatelessWidget {
  const _ComposerSvgButton({required this.asset, required this.onPressed});

  final String asset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: ValueKey('chat-composer-$asset'),
      width: 32,
      height: 32,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Center(
          child: SvgPicture.asset(
            'assets/icons/$asset',
            package: 'chatkit',
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(
              onPressed == null
                  ? ChatTheme.secondaryText
                  : ChatTheme.incomingText,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma's send control: a 48x32 blue stadium holding the paper-plane glyph.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('chat-composer-send'),
      width: 48,
      height: 32,
      child: Material(
        color: onPressed == null ? ChatTheme.secondaryText : ChatTheme.primary,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Center(
            child: SvgPicture.asset(
              'assets/icons/chat_send.svg',
              package: 'chatkit',
              width: 17,
              height: 17,
              colorFilter: ColorFilter.mode(
                ChatTheme.outgoingText,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
