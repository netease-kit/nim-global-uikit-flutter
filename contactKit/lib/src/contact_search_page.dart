// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_theme.dart';
import 'widgets/contact_avatar.dart';

/// Global search for friends and joined teams.
class ContactSearchPage extends ConsumerStatefulWidget {
  const ContactSearchPage({super.key});

  @override
  ConsumerState<ContactSearchPage> createState() => _ContactSearchPageState();
}

class _ContactSearchPageState extends ConsumerState<ContactSearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  List<FriendSummary>? _friends;
  List<TeamSummary>? _teams;
  bool _loading = false;
  bool _failed = false;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final friends = _filteredFriends(_query);
    final teams = _filteredTeams(_query);
    final hasQuery = _query.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      appBar: AppBar(title: Text(localizations.searchTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: _onChanged,
                decoration: InputDecoration(
                  hintText: localizations.searchHint,
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _controller.clear();
                      setState(() {
                        _query = '';
                        _failed = false;
                      });
                    },
                    icon: Icon(Icons.close),
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            if (_loading)
              const LinearProgressIndicator(minHeight: 2)
            else if (_failed)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  localizations.searchFailed,
                  style: TextStyle(color: ContactTheme.unread),
                ),
              ),
            Expanded(
              child: !hasQuery
                  ? const SizedBox.shrink()
                  : ListView(
                      children: [
                        if (friends.isNotEmpty) ...[
                          _GroupTitle(title: localizations.friendsTab),
                          for (final friend in friends)
                            ListTile(
                              leading: ContactAvatar(
                                accountId: friend.accountId,
                                title: friend.title,
                                avatarUrl: friend.avatarUrl,
                              ),
                              title: Text(friend.title),
                              onTap: () => _openFriend(friend),
                            ),
                        ],
                        if (teams.isNotEmpty) ...[
                          _GroupTitle(title: localizations.myGroupsTab),
                          for (final team in teams)
                            ListTile(
                              leading: ContactAvatar(
                                accountId: team.teamId,
                                title: team.name,
                                avatarUrl: team.avatarUrl,
                              ),
                              title: Text(team.name),
                              onTap: () => _openTeam(team),
                            ),
                        ],
                        if (!_loading &&
                            !_failed &&
                            friends.isEmpty &&
                            teams.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                localizations.noSearchResults,
                                style: TextStyle(
                                  color: ContactTheme.secondaryText,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _onChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), _ensureData);
  }

  Future<void> _ensureData() async {
    if (_friends != null && _teams != null) {
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final friends = await ref.read(friendRepositoryProvider).loadFriends();
      final teams = await ref.read(teamRepositoryProvider).loadJoinedTeams();
      if (!mounted) {
        return;
      }
      setState(() {
        _friends = friends;
        _teams = teams;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  List<FriendSummary> _filteredFriends(String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) {
      return const <FriendSummary>[];
    }
    return (_friends ?? const <FriendSummary>[])
        .where((item) => item.title.toLowerCase().contains(value))
        .toList(growable: false);
  }

  List<TeamSummary> _filteredTeams(String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) {
      return const <TeamSummary>[];
    }
    return (_teams ?? const <TeamSummary>[])
        .where((item) => item.name.toLowerCase().contains(value))
        .toList(growable: false);
  }

  Future<void> _openFriend(FriendSummary friend) async {
    final conversationId = await ref
        .read(conversationIdServiceProvider)
        .p2pConversationId(friend.accountId);
    if (conversationId == null || !mounted) {
      return;
    }
    await context.pushNamed(
      UIKitRouteNames.chat,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.conversationType: 'p2p',
      },
    );
  }

  Future<void> _openTeam(TeamSummary team) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final profile =
        await ref.read(teamRepositoryProvider).searchTeam(team.teamId);
    if (!mounted) {
      return;
    }
    if (profile == null || !profile.isValid) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(localizations.groupInvalidTitle),
          content: Text(localizations.groupInvalidMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localizations.confirm),
            ),
          ],
        ),
      );
      setState(() {
        _teams = _teams
            ?.where((item) => item.teamId != team.teamId)
            .toList(growable: false);
      });
      return;
    }
    final conversationId = await ref
        .read(conversationIdServiceProvider)
        .teamConversationId(team.teamId);
    if (conversationId == null || !mounted) {
      return;
    }
    await context.pushNamed(
      UIKitRouteNames.chat,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.conversationType: 'team',
      },
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          color: ContactTheme.secondaryText,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
