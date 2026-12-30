// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'chat_forward.dart';
import 'chat_media_capability.dart';
import 'chat_theme.dart';
import 'figma_circle_button.dart';

/// Displays image messages of a conversation with horizontal paging.
///
/// Figma node `24349-22659`: white preview surface with glass close, share and
/// download buttons, and the image centered at its natural aspect ratio.
class ChatImageViewerPage extends ConsumerStatefulWidget {
  const ChatImageViewerPage({
    super.key,
    required this.conversationId,
    required this.messageId,
  });

  final String conversationId;
  final String messageId;

  @override
  ConsumerState<ChatImageViewerPage> createState() =>
      _ChatImageViewerPageState();
}

class _ChatImageViewerPageState extends ConsumerState<ChatImageViewerPage> {
  final _images = <ChatMessage>[];
  PageController? _pageController;
  int _index = 0;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final repository = ref.read(chatMessageRepositoryProvider);
      final page = await repository.loadHistory(
        conversationId: widget.conversationId,
        limit: 100,
      );
      final images = page.messages
          .where((message) => message.type == ChatMessageType.image)
          .toList();
      if (!images.any((message) => message.id == widget.messageId)) {
        try {
          final selected = await repository.loadMessage(widget.messageId);
          if (selected != null && selected.type == ChatMessageType.image) {
            images.add(selected);
          }
        } catch (_) {
          // The viewer falls back to the first loaded image.
        }
      }
      final initial =
          images.indexWhere((message) => message.id == widget.messageId);
      final index = initial < 0 ? 0 : initial;
      final controller = PageController(initialPage: index);
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() {
        _images.addAll(images);
        _index = index;
        _pageController = controller;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  ChatMessage? get _current {
    if (_index < 0 || _index >= _images.length) return null;
    return _images[_index];
  }

  void _close() {
    Navigator.of(context).maybePop();
  }

  Future<void> _share() async {
    final message = _current;
    if (message == null) return;
    await forwardChatMessage(
      context: context,
      ref: ref,
      message: message,
    );
  }

  Future<void> _download() async {
    final message = _current;
    final attachment = message?.attachment;
    if (attachment == null) {
      _showSaveResult(false);
      return;
    }
    final saved = await resolveChatMediaCapability(
      ref.read(chatMediaCapabilityProvider),
    ).saveAttachment(
      attachment,
      video: false,
    );
    if (!mounted) return;
    _showSaveResult(saved);
  }

  void _showSaveResult(bool saved) {
    final localizations = ChatKitLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? localizations.saveSuccess : localizations.saveFailed,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_failed) {
      content = Center(child: Text(localizations.loadFailed));
    } else if (_images.isEmpty) {
      content = Center(child: Text(localizations.noImage));
    } else {
      content = PageView.builder(
        controller: _pageController,
        itemCount: _images.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) {
          return _ImagePreview(message: _images[index]);
        },
      );
    }
    return Scaffold(
      backgroundColor: ChatTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _PreviewTopBar(
              onClose: _close,
              onShare: _share,
              onDownload: _download,
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// Plays one video message in the same preview surface as images.
class ChatVideoPlayerPage extends ConsumerStatefulWidget {
  const ChatVideoPlayerPage({
    super.key,
    required this.conversationId,
    required this.messageId,
  });

  final String conversationId;
  final String messageId;

  @override
  ConsumerState<ChatVideoPlayerPage> createState() =>
      _ChatVideoPlayerPageState();
}

class _ChatVideoPlayerPageState extends ConsumerState<ChatVideoPlayerPage> {
  ChatMessage? _message;
  VideoPlayerController? _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final message = await ref
          .read(chatMessageRepositoryProvider)
          .loadMessage(widget.messageId);
      final attachment = message?.attachment;
      if (message == null || attachment == null) {
        if (mounted) {
          setState(() {
            _loading = false;
            _failed = true;
          });
        }
        return;
      }
      final localPath = attachment.localPath;
      final url = attachment.url;
      final VideoPlayerController controller;
      if (localPath != null && localPath.isNotEmpty) {
        controller = VideoPlayerController.file(File(localPath));
      } else if (url != null && url.isNotEmpty) {
        controller = VideoPlayerController.networkUrl(Uri.parse(url));
      } else {
        throw StateError('Video attachment has no path or URL');
      }
      await controller.initialize();
      controller.addListener(_onChanged);
      await controller.play();
      if (!mounted) {
        controller.removeListener(_onChanged);
        await controller.dispose();
        return;
      }
      setState(() {
        _message = message;
        _controller = controller;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _onChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _togglePlay() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
  }

  void _close() {
    Navigator.of(context).maybePop();
  }

  Future<void> _share() async {
    final message = _message;
    if (message == null) return;
    await forwardChatMessage(
      context: context,
      ref: ref,
      message: message,
    );
  }

  Future<void> _download() async {
    final attachment = _message?.attachment;
    if (attachment == null) {
      _showSaveResult(false);
      return;
    }
    final saved = await resolveChatMediaCapability(
      ref.read(chatMediaCapabilityProvider),
    ).saveAttachment(
      attachment,
      video: true,
    );
    if (!mounted) return;
    _showSaveResult(saved);
  }

  void _showSaveResult(bool saved) {
    final localizations = ChatKitLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? localizations.saveSuccess : localizations.saveFailed,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller?.removeListener(_onChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final controller = _controller;
    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_failed) {
      content = Center(child: Text(localizations.failedToLoadVideo));
    } else if (controller == null || !controller.value.isInitialized) {
      content = const Center(child: CircularProgressIndicator());
    } else {
      content = Padding(
        padding: const EdgeInsets.only(bottom: 40),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = _fitMediaSize(
              Size(constraints.maxWidth, constraints.maxHeight),
              controller.value.aspectRatio,
            );
            return Center(
              child: SizedBox(
                width: size.width,
                height: size.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: Colors.black),
                    VideoPlayer(controller),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _togglePlay,
                      child: const SizedBox.expand(),
                    ),
                    // Figma `24087-12850`: the play/pause control, the
                    // progress line with its white knob and the total
                    // duration sit over the bottom edge of the video.
                    PositionedDirectional(
                      start: 0,
                      end: 0,
                      bottom: 15,
                      child: _VideoControlBar(
                        controller: controller,
                        onTogglePlay: _togglePlay,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }
    return Scaffold(
      backgroundColor: ChatTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _PreviewTopBar(
              onClose: _close,
              onShare: _share,
              onDownload: _download,
            ),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}

/// Figma `24087-12850`: a 48pt control strip with a 32pt play/pause button,
/// a 6pt white progress line with a 19.5pt white knob and the total duration.
class _VideoControlBar extends StatefulWidget {
  const _VideoControlBar({
    required this.controller,
    required this.onTogglePlay,
  });

  final VideoPlayerController controller;
  final VoidCallback onTogglePlay;

  @override
  State<_VideoControlBar> createState() => _VideoControlBarState();
}

class _VideoControlBarState extends State<_VideoControlBar> {
  static const _knobSize = 19.5;
  static const _trackHeight = 6.0;
  static const _barHeight = 32.0;

  /// Knob position while the user drags the line; null when following playback.
  double? _dragFraction;

  void _setFraction(double dx, double width) {
    final usable = width - _knobSize;
    if (usable <= 0) return;
    final fraction = ((dx - _knobSize / 2) / usable).clamp(0.0, 1.0);
    if (fraction != _dragFraction) {
      setState(() => _dragFraction = fraction);
    }
  }

  Future<void> _seekToFraction(double fraction) async {
    final duration = widget.controller.value.duration;
    if (duration <= Duration.zero) return;
    await widget.controller.seekTo(duration * fraction);
  }

  Future<void> _finishScrub() async {
    final fraction = _dragFraction;
    if (fraction != null) {
      await _seekToFraction(fraction);
    }
    if (mounted) {
      setState(() => _dragFraction = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: widget.controller,
      builder: (context, value, child) {
        final duration = value.duration;
        final position =
            _dragFraction == null ? value.position : duration * _dragFraction!;
        final fraction = duration.inMilliseconds > 0
            ? (position.inMilliseconds / duration.inMilliseconds)
                .clamp(0.0, 1.0)
            : 0.0;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SizedBox(
            height: _barHeight + 16,
            child: Row(
              children: [
                Semantics(
                  button: true,
                  child: GestureDetector(
                    key: const ValueKey('chat-video-play-toggle'),
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.onTogglePlay,
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: Icon(
                        value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final usable =
                          width > _knobSize ? width - _knobSize : 0.0;
                      final knobLeft = fraction * usable;
                      return GestureDetector(
                        key: const ValueKey('chat-video-progress'),
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (details) {
                          _setFraction(details.localPosition.dx, width);
                          _finishScrub();
                        },
                        onHorizontalDragStart: (details) =>
                            _setFraction(details.localPosition.dx, width),
                        onHorizontalDragUpdate: (details) =>
                            _setFraction(details.localPosition.dx, width),
                        onHorizontalDragEnd: (_) => _finishScrub(),
                        onHorizontalDragCancel: _finishScrub,
                        child: SizedBox(
                          height: _barHeight,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: (_barHeight - _trackHeight) / 2,
                                child: Container(
                                  height: _trackHeight,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: .8),
                                    borderRadius: BorderRadius.circular(
                                      _trackHeight / 2,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 0,
                                top: (_barHeight - _trackHeight) / 2,
                                width: (knobLeft + _knobSize / 2)
                                    .clamp(0.0, width)
                                    .toDouble(),
                                child: Container(
                                  height: _trackHeight,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(
                                      _trackHeight / 2,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: knobLeft,
                                top: (_barHeight - _knobSize) / 2,
                                child: Container(
                                  width: _knobSize,
                                  height: _knobSize,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 20),
                SizedBox(
                  width: 40,
                  child: Text(
                    _formatVideoTime(duration),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _formatVideoTime(Duration duration) {
  final total = duration.inSeconds;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }
  return '$minutes:$seconds';
}

class _PreviewTopBar extends StatelessWidget {
  const _PreviewTopBar({
    required this.onClose,
    required this.onShare,
    required this.onDownload,
  });

  final VoidCallback onClose;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            FigmaCircleButton(
              asset: 'chat_preview_close.svg',
              iconSize: 14,
              onPressed: onClose,
            ),
            const Spacer(),
            FigmaCircleButton(
              asset: 'chat_preview_share.svg',
              onPressed: onShare,
            ),
            const SizedBox(width: 12),
            FigmaCircleButton(
              asset: 'chat_preview_download.svg',
              onPressed: onDownload,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachment;
    final aspect = _mediaAspect(attachment);
    Widget image;
    final localPath = attachment?.localPath;
    final url = attachment?.url;
    if (localPath != null && localPath.isNotEmpty) {
      image = Image.file(
        File(localPath),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _brokenImage(),
      );
    } else if (url != null && url.isNotEmpty) {
      image = Image.network(
        url,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _brokenImage(),
      );
    } else {
      image = _brokenImage();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 40),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = _fitMediaSize(
            Size(constraints.maxWidth, constraints.maxHeight),
            aspect,
          );
          return Center(
            child: SizedBox(
              width: size.width,
              height: size.height,
              child: ColoredBox(
                color: ChatTheme.searchFieldBackground,
                child: InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: image,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _brokenImage() {
    return Center(
      child: Icon(
        Icons.broken_image,
        size: 64,
        color: ChatTheme.secondaryText,
      ),
    );
  }
}

double _mediaAspect(ChatAttachment? attachment) {
  final width = attachment?.width ?? 0;
  final height = attachment?.height ?? 0;
  if (width > 0 && height > 0) {
    return width / height;
  }
  return 1;
}

Size _fitMediaSize(Size available, double aspect) {
  if (available.width <= 0 || available.height <= 0) {
    return Size.zero;
  }
  final safeAspect = aspect > 0 ? aspect : 1.0;
  var width = available.width;
  var height = width / safeAspect;
  if (height > available.height) {
    height = available.height;
    width = height * safeAspect;
  }
  return Size(width, height);
}
