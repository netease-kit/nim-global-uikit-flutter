// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'avatar.dart';
import 'chat_file_icon.dart';
import 'chat_forward.dart';
import 'chat_message_text.dart';
import 'chat_sender_identity.dart';
import 'chat_theme.dart';
import 'chat_time.dart';
import 'figma_circle_button.dart';

enum _SearchTab { messages, documents, media }

_SearchTab _parseSearchTab(String? value) {
  switch (value) {
    case ChatSearchTabs.documents:
      return _SearchTab.documents;
    case ChatSearchTabs.media:
      return _SearchTab.media;
    case ChatSearchTabs.messages:
    default:
      return _SearchTab.messages;
  }
}

/// Searches messages of one conversation.
///
/// Figma nodes `24297-14000`, `24333-20285`, `24461-20455`, `24536-16084`,
/// `24422-18104`, `24347-21613`: a search field with Messages / Documents /
/// Photos-Videos tabs. The initial tab is selected by the caller.
class ChatSearchPage extends ConsumerStatefulWidget {
  const ChatSearchPage({
    super.key,
    required this.conversationId,
    this.initialTab = ChatSearchTabs.messages,
  });

  final String conversationId;
  final String initialTab;

  @override
  ConsumerState<ChatSearchPage> createState() => _ChatSearchPageState();
}

class _ChatSearchPageState extends ConsumerState<ChatSearchPage> {
  static const _pageSize = 30;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  late _SearchTab _tab;
  String _keyword = '';
  final _items = <ChatMessage>[];
  ChatMessageAnchor? _anchor;
  String _nextPageToken = '';
  ChatSearchSource? _source;
  bool _hasMore = false;
  bool _loading = false;
  bool _loadingMore = false;
  bool _failed = false;
  bool _loaded = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _tab = _parseSearchTab(widget.initialTab);
    _searchController.addListener(_onSearchTextChanged);
    _scrollController.addListener(_onScroll);
    _load(reset: true);
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_onSearchTextChanged)
      ..dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onSearchTextChanged() {
    if (_searchController.text.trim().isEmpty && _keyword.isNotEmpty) {
      _keyword = '';
      _load(reset: true);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < 300) {
      _load(reset: false);
    }
  }

  void _submitSearch(String value) {
    final keyword = value.trim();
    if (keyword == _keyword && _loaded && !_failed) {
      return;
    }
    _keyword = keyword;
    _load(reset: true);
  }

  void _selectTab(_SearchTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    _keyword = _searchController.text.trim();
    _load(reset: true);
  }

  void _reload() {
    _load(reset: true);
  }

  Set<ChatMessageType> _typesFor(_SearchTab tab) {
    switch (tab) {
      case _SearchTab.messages:
        return const <ChatMessageType>{};
      case _SearchTab.documents:
        return const <ChatMessageType>{ChatMessageType.file};
      case _SearchTab.media:
        return const <ChatMessageType>{
          ChatMessageType.image,
          ChatMessageType.video,
        };
    }
  }

  Future<void> _load({required bool reset}) async {
    if (!reset && (_loading || _loadingMore || !_hasMore || !_loaded)) {
      return;
    }
    final requestId = reset ? ++_requestId : _requestId;
    final tab = _tab;
    final keyword = _keyword;
    if (reset) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
      setState(() {
        _items.clear();
        _anchor = null;
        _nextPageToken = '';
        _source = null;
        _hasMore = false;
        _failed = false;
        _loaded = false;
        _loading = false;
        _loadingMore = false;
      });
    }
    if (tab == _SearchTab.messages && keyword.isEmpty) {
      setState(() => _loaded = true);
      return;
    }
    setState(() {
      if (reset) {
        _loading = true;
      } else {
        _loadingMore = true;
      }
      _failed = false;
    });
    try {
      if (keyword.isEmpty) {
        final repository = ref.read(chatContentRepositoryProvider);
        final page = tab == _SearchTab.media
            ? await repository.loadMediaMessages(
                conversationId: widget.conversationId,
                limit: _pageSize,
                anchor: reset ? null : _anchor,
              )
            : await repository.loadDocumentMessages(
                conversationId: widget.conversationId,
                limit: _pageSize,
                anchor: reset ? null : _anchor,
              );
        if (!mounted || requestId != _requestId) return;
        setState(() {
          _items.addAll(page.messages);
          _hasMore = page.hasMore;
          _anchor = page.nextAnchor;
          _loaded = true;
          _loading = false;
          _loadingMore = false;
        });
      } else {
        final repository = ref.read(messageSearchRepositoryProvider);
        final page = await repository.search(
          conversationId: widget.conversationId,
          keyword: keyword,
          types: _typesFor(tab),
          pageToken: reset ? '' : _nextPageToken,
          source: reset ? null : _source,
        );
        if (!mounted || requestId != _requestId) return;
        setState(() {
          _items.addAll(page.messages);
          _hasMore = page.hasMore;
          _nextPageToken = page.nextPageToken;
          _source = page.source;
          _loaded = true;
          _loading = false;
          _loadingMore = false;
        });
      }
      _scheduleAutoLoadMore();
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _failed = true;
        _loaded = true;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _scheduleAutoLoadMore() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (_scrollController.position.extentAfter < 200) {
        _load(reset: false);
      }
    });
  }

  void _selectMessage(ChatMessage message) {
    if (context.canPop()) {
      context.pop<String>(message.id);
    } else {
      Navigator.of(context).pop(message.id);
    }
  }

  void _openMedia(ChatMessage message) {
    final route = message.type == ChatMessageType.video
        ? UIKitRouteNames.chatVideo
        : UIKitRouteNames.chatImage;
    context.pushNamed(
      route,
      queryParameters: {
        UIKitRouteParams.conversationId: widget.conversationId,
        UIKitRouteParams.messageId: message.id,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: ChatTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _SearchHeader(
              controller: _searchController,
              onBack: () => Navigator.of(context).maybePop(),
              onSubmitted: _submitSearch,
            ),
            const SizedBox(height: 8),
            _SearchTabBar(
              tab: _tab,
              compact: _keyword.isNotEmpty,
              onSelected: _selectTab,
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildContent(context, localizations)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ChatKitLocalizations localizations,
  ) {
    if (_tab == _SearchTab.messages && _keyword.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 200),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                'assets/icons/chat_search_initial.svg',
                package: 'chatkit',
                width: 122,
                height: 91,
              ),
              const SizedBox(height: 10),
              Text(
                localizations.searchMessagesPrompt,
                style: TextStyle(
                  color: ChatTheme.headerSubtitle,
                  fontSize: 13,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (_loading && _items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_failed && _items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizations.loadFailed),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _reload,
              child: Text(localizations.retry),
            ),
          ],
        ),
      );
    }
    if (_loaded && _items.isEmpty) {
      return Center(
        child: Text(_emptyText(localizations)),
      );
    }
    if (_items.isEmpty) {
      return const SizedBox.shrink();
    }
    switch (_tab) {
      case _SearchTab.messages:
        return _buildMessageResults(localizations);
      case _SearchTab.documents:
        return _buildDocumentResults(localizations);
      case _SearchTab.media:
        return _buildMediaGrid(localizations);
    }
  }

  String _emptyText(ChatKitLocalizations localizations) {
    if (_keyword.isNotEmpty) {
      return localizations.noSearchResults;
    }
    if (_tab == _SearchTab.documents) {
      return localizations.noDocuments;
    }
    if (_tab == _SearchTab.media) {
      return localizations.noMedia;
    }
    return localizations.noSearchResults;
  }

  Widget _buildMessageResults(ChatKitLocalizations localizations) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index.isOdd) {
                  return const SizedBox(height: 10);
                }
                final message = _items[index ~/ 2];
                return _MessageResultTile(
                  conversationId: widget.conversationId,
                  message: message,
                  keyword: _keyword,
                  onTap: () => _selectMessage(message),
                );
              },
              childCount: _items.length * 2 - 1,
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildFooter(localizations)),
      ],
    );
  }

  Widget _buildDocumentResults(ChatKitLocalizations localizations) {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index.isOdd) {
                  return const SizedBox(height: 8);
                }
                final message = _items[index ~/ 2];
                return _DocumentResultTile(
                  conversationId: widget.conversationId,
                  message: message,
                  keyword: _keyword,
                  onSelect: () => _selectMessage(message),
                );
              },
              childCount: _items.length * 2 - 1,
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildFooter(localizations)),
      ],
    );
  }

  Widget _buildMediaGrid(ChatKitLocalizations localizations) {
    final sections = <_MediaSection>[];
    final byMonth = <String, _MediaSection>{};
    for (final message in _items) {
      final key = '${message.timestamp.year}-${message.timestamp.month}';
      final section = byMonth.putIfAbsent(key, () {
        final created = _MediaSection(
          label: _formatMonth(message.timestamp, context),
        );
        sections.add(created);
        return created;
      });
      section.messages.add(message);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          for (final section in sections) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  section.label,
                  style: TextStyle(
                    color: ChatTheme.headerSubtitle,
                    fontSize: 13,
                    height: 1.2,
                  ),
                ),
              ),
            ),
            SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                childAspectRatio: 92 / 88,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final message = section.messages[index];
                  return _MediaThumbnail(
                    message: message,
                    onTap: () => _openMedia(message),
                  );
                },
                childCount: section.messages.length,
              ),
            ),
          ],
          SliverToBoxAdapter(child: _buildFooter(localizations)),
        ],
      ),
    );
  }

  Widget _buildFooter(ChatKitLocalizations localizations) {
    if (_loadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (_failed && _items.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: TextButton(
            onPressed: () => _load(reset: false),
            child: Text(localizations.retry),
          ),
        ),
      );
    }
    return const SizedBox(height: 16);
  }

  String _formatMonth(DateTime time, BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final pattern = time.year == DateTime.now().year ? 'MMMM' : 'MMMM yyyy';
    try {
      return DateFormat(pattern, locale).format(time);
    } catch (_) {
      return DateFormat(pattern).format(time);
    }
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader({
    required this.controller,
    required this.onBack,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final VoidCallback onBack;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            FigmaCircleButton(
              asset: 'chat_back.svg',
              onPressed: onBack,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: ChatTheme.searchFieldBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(
                      'assets/icons/chat_search.svg',
                      package: 'chatkit',
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(
                        ChatTheme.labelText,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        textInputAction: TextInputAction.search,
                        onSubmitted: onSubmitted,
                        style: TextStyle(
                          color: ChatTheme.incomingText,
                          fontSize: 15,
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: localizations.searchHint,
                          hintStyle: TextStyle(
                            color: ChatTheme.secondaryText,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchTabBar extends StatelessWidget {
  const _SearchTabBar({
    required this.tab,
    required this.compact,
    required this.onSelected,
  });

  final _SearchTab tab;
  final bool compact;
  final ValueChanged<_SearchTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final fontSize = compact ? 13.0 : 15.0;
    final gap = compact ? 24.0 : 20.0;
    final height = compact ? 36.0 : 42.0;
    final tabs = <_SearchTab, String>{
      _SearchTab.messages: localizations.messagesTab,
      _SearchTab.documents: localizations.documentsTab,
      _SearchTab.media: localizations.photosVideosTab,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: height - 1,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in tabs.entries) ...[
                    if (entry.key != tabs.keys.first) SizedBox(width: gap),
                    _SearchTabButton(
                      label: entry.value,
                      selected: tab == entry.key,
                      fontSize: fontSize,
                      onTap: () => onSelected(entry.key),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Container(height: 1, color: ChatTheme.groupDivider),
        ],
      ),
    );
  }
}

class _SearchTabButton extends StatelessWidget {
  const _SearchTabButton({
    required this.label,
    required this.selected,
    required this.fontSize,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final double fontSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? ChatTheme.incomingText : Colors.transparent,
              width: 1,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? ChatTheme.incomingText : ChatTheme.headerSubtitle,
            fontSize: fontSize,
            fontWeight: FontWeight.w400,
            height: fontSize == 13 ? 1.2 : 1.5,
          ),
        ),
      ),
    );
  }
}

class _MessageResultTile extends ConsumerWidget {
  const _MessageResultTile({
    required this.conversationId,
    required this.message,
    required this.keyword,
    required this.onTap,
  });

  final String conversationId;
  final ChatMessage message;
  final String keyword;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ChatKitLocalizations.of(context)!;
    final identity = ref
        .watch(
          chatMessageSenderProvider(
            ChatMessageSenderLookup(
              conversationId: conversationId,
              accountId: message.senderId,
            ),
          ),
        )
        .valueOrNull;
    final fallbackName = message.isOutgoing
        ? localizations.me
        : (message.senderName ?? message.senderId);
    final name = identity?.name ?? fallbackName;
    final avatarLabel =
        identity?.avatarLabel ?? message.senderName ?? message.senderId;
    final avatarUrl = identity?.avatarUrl ?? message.senderAvatar;
    final snippet = chatMessageSearchSnippet(message, localizations, keyword);
    final baseStyle = TextStyle(
      color: ChatTheme.incomingText,
      fontSize: 15,
      height: 1.5,
    );
    final highlightStyle = baseStyle.copyWith(color: ChatTheme.primary);
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 59,
        child: Row(
          children: [
            ChatAvatar(
              title: avatarLabel,
              avatarUrl: avatarUrl,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ChatTheme.headerSubtitle,
                              fontSize: 13,
                              height: 16 / 13,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatChatTimestamp(message.timestamp),
                          style: TextStyle(
                            color: ChatTheme.secondaryText,
                            fontSize: 12,
                            height: 16 / 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    highlightedText(
                      snippet,
                      keyword,
                      style: baseStyle,
                      highlightStyle: highlightStyle,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentResultTile extends ConsumerWidget {
  const _DocumentResultTile({
    required this.conversationId,
    required this.message,
    required this.keyword,
    required this.onSelect,
  });

  final String conversationId;
  final ChatMessage message;
  final String keyword;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ChatKitLocalizations.of(context)!;
    final identity = ref
        .watch(
          chatMessageSenderProvider(
            ChatMessageSenderLookup(
              conversationId: conversationId,
              accountId: message.senderId,
            ),
          ),
        )
        .valueOrNull;
    final fallbackName = message.isOutgoing
        ? localizations.me
        : (message.senderName ?? message.senderId);
    final senderName = identity?.name ?? fallbackName;
    final fileName = message.attachment?.fileName;
    final displayName = fileName != null && fileName.trim().isNotEmpty
        ? fileName
        : localizations.file;
    final date = _formatListDate(message.timestamp, context);
    final baseStyle = TextStyle(
      color: ChatTheme.incomingText,
      fontSize: 15,
      height: 1.5,
    );
    final highlightStyle = baseStyle.copyWith(color: ChatTheme.primary);
    return SizedBox(
      height: 57,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onSelect,
              child: Row(
                children: [
                  ChatFileTypeIcon(fileName: fileName, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          highlightedText(
                            displayName,
                            keyword,
                            style: baseStyle,
                            highlightStyle: highlightStyle,
                            maxLines: 1,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  senderName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: ChatTheme.secondaryText,
                                    fontSize: 13,
                                    height: 16 / 13,
                                  ),
                                ),
                              ),
                              Text(
                                ' · $date',
                                maxLines: 1,
                                style: TextStyle(
                                  color: ChatTheme.secondaryText,
                                  fontSize: 13,
                                  height: 16 / 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          _DocumentMoreButton(
            onSelect: onSelect,
            onForward: () => forwardChatMessage(
              context: context,
              ref: ref,
              message: message,
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentMoreButton extends StatelessWidget {
  const _DocumentMoreButton({
    required this.onSelect,
    required this.onForward,
  });

  final VoidCallback onSelect;
  final VoidCallback onForward;

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return PopupMenuButton<String>(
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      padding: EdgeInsets.zero,
      onSelected: (value) {
        if (value == 'forward') {
          onForward();
        } else if (value == 'locate') {
          onSelect();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          value: 'forward',
          child: Text(localizations.forward),
        ),
        PopupMenuItem<String>(
          value: 'locate',
          child: Text(localizations.locateMessage),
        ),
      ],
      child: SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: SvgPicture.asset(
            'assets/icons/chat_more.svg',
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
    );
  }
}

class _MediaThumbnail extends StatelessWidget {
  const _MediaThumbnail({required this.message, required this.onTap});

  final ChatMessage message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final attachment = message.attachment;
    final isVideo = message.type == ChatMessageType.video;
    final localPath = attachment?.localPath;
    final url = attachment?.url;
    Widget preview;
    if (isVideo) {
      preview = ColoredBox(
        color: ChatTheme.inputBackground,
        child: Center(
          child: Icon(
            Icons.play_circle_fill,
            size: 28,
            color: ChatTheme.secondaryText,
          ),
        ),
      );
    } else if (localPath != null && localPath.isNotEmpty) {
      preview = Image.file(
        File(localPath),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    } else if (url != null && url.isNotEmpty) {
      preview = Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
      );
    } else {
      preview = _placeholder();
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: Stack(
        fit: StackFit.expand,
        children: [
          preview,
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: ValueKey('chatSearchMediaTap-${message.id}'),
              onTap: onTap,
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return ColoredBox(
      color: ChatTheme.inputBackground,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 28,
          color: ChatTheme.secondaryText,
        ),
      ),
    );
  }
}

class _MediaSection {
  _MediaSection({required this.label});

  final String label;
  final List<ChatMessage> messages = <ChatMessage>[];
}

String _formatListDate(DateTime time, BuildContext context) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    final format = time.year == DateTime.now().year
        ? DateFormat.MMMd(locale)
        : DateFormat.yMMMd(locale);
    return format.format(time);
  } catch (_) {
    final format = time.year == DateTime.now().year
        ? DateFormat.MMMd()
        : DateFormat.yMMMd();
    return format.format(time);
  }
}
