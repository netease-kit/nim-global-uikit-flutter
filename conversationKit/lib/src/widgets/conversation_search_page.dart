// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/conversation_kit_localizations.dart';
import 'conversation_theme.dart';

/// Global search over friends and teams, matching the Figma search page.
class ConversationSearchPage extends ConsumerStatefulWidget {
  /// Creates the search page.
  const ConversationSearchPage({super.key, this.onOpenConversation});

  /// Called when a result row is tapped; the page pops itself first.
  final void Function(String conversationId, String title)? onOpenConversation;

  @override
  ConsumerState<ConversationSearchPage> createState() =>
      _ConversationSearchPageState();
}

class _ConversationSearchPageState
    extends ConsumerState<ConversationSearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<FriendSearchResult> _friends = const [];
  List<TeamSearchResult> _teams = const [];
  bool _loading = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _friends = const [];
        _teams = const [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(query));
  }

  Future<void> _search(String query) async {
    final repository = ref.read(searchRepositoryProvider);
    try {
      final friends = await repository.searchFriends(query);
      final teams = await repository.searchTeams(query);
      if (!mounted) return;
      setState(() {
        _friends = friends;
        _teams = teams;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ConversationKitLocalizations.of(context)!;
    final discussions = _teams.where((team) => !team.advanced).toList();
    final advanced = _teams.where((team) => team.advanced).toList();
    return Scaffold(
      backgroundColor: ConversationTheme.pageBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
              child: Row(
                children: [
                  _BackCircleButton(
                      onTap: () => Navigator.of(context).maybePop()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SearchField(
                      controller: _controller,
                      hint: localizations.searchMessage,
                      onChanged: _onChanged,
                      onClear: () {
                        _controller.clear();
                        _onChanged('');
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  _section(localizations.friends, [
                    for (final friend in _friends)
                      _ResultRow(
                        title: friend.title,
                        avatarUrl: friend.avatarUrl,
                        initials: _initials(friend.title, friend.accountId),
                        colorSeed: friend.accountId,
                        hit: friend.hit,
                        onTap: () => _open(
                          'p2p|1|${friend.accountId}',
                          friend.title,
                        ),
                      ),
                  ]),
                  _section(localizations.discussionGroup, [
                    for (final team in discussions)
                      _ResultRow(
                        title: team.title,
                        avatarUrl: team.avatarUrl,
                        initials: _initials(team.title, team.teamId),
                        colorSeed: team.teamId,
                        hit: team.hit,
                        onTap: () => _open('team|1|${team.teamId}', team.title),
                      ),
                  ]),
                  _section(localizations.advancedGroup, [
                    for (final team in advanced)
                      _ResultRow(
                        title: team.title,
                        avatarUrl: team.avatarUrl,
                        initials: _initials(team.title, team.teamId),
                        colorSeed: team.teamId,
                        hit: team.hit,
                        onTap: () => _open('team|1|${team.teamId}', team.title),
                      ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              color: ConversationTheme.secondaryText,
            ),
          ),
        ),
        ...rows,
      ],
    );
  }

  void _open(String conversationId, String title) {
    Navigator.of(context).maybePop();
    widget.onOpenConversation?.call(conversationId, title);
  }

  /// Avatar text: teamName, falling back to the id; first two characters.
  static String _initials(String title, String fallbackId) {
    final value = title.trim().isEmpty ? fallbackId : title.trim();
    return value.characters.take(2).toString().toUpperCase();
  }
}

class _BackCircleButton extends StatelessWidget {
  const _BackCircleButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: ConversationTheme.floatingButtonBackground,
          shape: BoxShape.circle,
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.chevron_left,
            size: 24,
            color: ConversationTheme.primaryText,
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: ConversationTheme.searchBackground,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search,
            size: 24,
            color: ConversationTheme.secondaryText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              style: TextStyle(
                fontSize: 16,
                color: ConversationTheme.primaryText,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: ConversationTheme.secondaryText,
                ),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.cancel,
                    size: 20,
                    color: ConversationTheme.searchClearIcon,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.title,
    required this.avatarUrl,
    required this.initials,
    required this.colorSeed,
    required this.hit,
    required this.onTap,
  });

  final String title;
  final String? avatarUrl;
  final String initials;
  final String colorSeed;
  final SearchHitRange? hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(left: 20),
        child: Row(
          children: [
            _Avatar(
              url: avatarUrl,
              initials: initials,
              colorSeed: colorSeed,
            ),
            const SizedBox(width: 24),
            Expanded(
              child: Container(
                height: 72,
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: ConversationTheme.searchDivider,
                      width: .5,
                    ),
                  ),
                ),
                child: _highlighted(title, hit),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _highlighted(String text, SearchHitRange? range) {
    final base = TextStyle(
      fontSize: 18,
      color: ConversationTheme.primaryText,
    );
    if (range == null || range.end > text.length) {
      return Text(text,
          maxLines: 1, overflow: TextOverflow.ellipsis, style: base);
    }
    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: base,
        children: [
          TextSpan(text: text.substring(0, range.start)),
          TextSpan(
            text: text.substring(range.start, range.end),
            style: TextStyle(color: ConversationTheme.searchHighlight),
          ),
          TextSpan(text: text.substring(range.end)),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.url,
    required this.initials,
    required this.colorSeed,
  });

  final String? url;
  final String initials;
  final String colorSeed;

  /// Same rule as the domestic client: a fixed palette picked by hashing the id.
  static const _palette = <Color>[
    Color(0xFF0078FF),
    Color(0xFF6C5CE7),
    Color(0xFFF5A623),
    Color(0xFF2ED573),
    Color(0xFFFF6B81),
    Color(0xFF00C2FF),
    Color(0xFF8E44AD),
    Color(0xFF20C997),
  ];

  @override
  Widget build(BuildContext context) {
    final image = url;
    if (image != null && image.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          image,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _initialAvatar(),
        ),
      );
    }
    return _initialAvatar();
  }

  Widget _initialAvatar() {
    final color = _palette[colorSeed.hashCode.abs() % _palette.length];
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
