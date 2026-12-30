// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_theme.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/search_controls.dart';

/// The group-ID search page used by the Join Group entry.
///
/// It follows Figma node `23551-15638` (empty state) and `24087-15163`
/// (group result). The search runs only when the keyboard search action is
/// submitted and looks a group up by its exact team ID. The trailing
/// `Request` pill is hidden for groups the current account already joined;
/// tapping a result opens the group chat when joined and the group
/// application page otherwise.
class TeamSearchPage extends ConsumerStatefulWidget {
  const TeamSearchPage({super.key});

  @override
  ConsumerState<TeamSearchPage> createState() => _TeamSearchPageState();
}

class _TeamSearchPageState extends ConsumerState<TeamSearchPage> {
  final _controller = TextEditingController();
  String _query = '';
  bool _searched = false;
  bool _loading = false;
  bool _failed = false;
  int _requestId = 0;
  TeamProfile? _team;

  @override
  void dispose() {
    _requestId++;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            ContactSearchHeader(
              title: localizations.teamSearchTitle,
              onBack: _goBack,
              backButtonKey: const ValueKey('team-search-back'),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 0),
              child: ContactSearchField(
                controller: _controller,
                hint: localizations.teamSearchHint,
                showClear: _query.isNotEmpty,
                onChanged: _onChanged,
                onSubmitted: _onSubmitted,
                onClear: _clear,
                fieldKey: const ValueKey('team-search-field'),
                clearKey: const ValueKey('team-search-clear'),
              ),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const LinearProgressIndicator(minHeight: 2)
            else
              const SizedBox(height: 2),
            Expanded(child: _buildBody(localizations)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(ContactKitLocalizations localizations) {
    if (_query.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    if (_loading) {
      return const SizedBox.shrink();
    }
    if (_failed) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            localizations.searchFailed,
            style: TextStyle(color: ContactTheme.unread),
          ),
        ),
      );
    }
    final team = _team;
    if (team == null) {
      if (!_searched) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            localizations.teamNotFound,
            style: TextStyle(color: ContactTheme.secondaryText),
          ),
        ),
      );
    }
    if (!team.isValid) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            localizations.groupInvalidMessage,
            style: TextStyle(color: ContactTheme.secondaryText),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _TeamResultRow(
          team: team,
          localizations: localizations,
          onTap: () => _openTeam(team),
          onRequest: () => _openTeamProfile(team),
        ),
      ],
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _onChanged(String value) {
    _requestId++;
    setState(() {
      _query = value;
      _searched = false;
      _loading = false;
      _failed = false;
      _team = null;
    });
  }

  void _onSubmitted(String value) {
    _search(value);
  }

  void _clear() {
    _controller.clear();
    _requestId++;
    setState(() {
      _query = '';
      _searched = false;
      _loading = false;
      _failed = false;
      _team = null;
    });
  }

  Future<void> _search(String value) async {
    final teamId = value.trim();
    if (teamId.isEmpty) {
      return;
    }
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _searched = true;
      _failed = false;
      _team = null;
    });
    try {
      final team = await ref.read(teamRepositoryProvider).searchTeam(teamId);
      if (!mounted || requestId != _requestId) {
        return;
      }
      setState(() {
        _team = team;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) {
        return;
      }
      setState(() {
        _failed = true;
        _loading = false;
        _team = null;
      });
    }
  }

  Future<void> _openTeam(TeamProfile team) async {
    if (!team.isJoined) {
      _openTeamProfile(team);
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

  void _openTeamProfile(TeamProfile team) {
    context.pushNamed(
      UIKitRouteNames.contactTeamProfile,
      queryParameters: {UIKitRouteParams.teamId: team.teamId},
    );
  }
}

class _TeamResultRow extends StatelessWidget {
  const _TeamResultRow({
    required this.team,
    required this.localizations,
    required this.onTap,
    required this.onRequest,
  });

  final TeamProfile team;
  final ContactKitLocalizations localizations;
  final VoidCallback onTap;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('team-search-result-${team.teamId}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        child: Row(
          children: [
            ContactAvatar(
              accountId: team.teamId,
              title: team.name,
              avatarUrl: team.avatarUrl,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: ContactTheme.divider),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ContactTheme.primaryText,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${localizations.teamIdPrefix}${team.teamId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ContactTheme.profileValueText,
                              fontSize: 13,
                              height: 15.6 / 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!team.isJoined) ...[
                      const SizedBox(width: 8),
                      _RequestPillButton(
                        label: localizations.request,
                        teamId: team.teamId,
                        onTap: onRequest,
                      ),
                    ],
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

class _RequestPillButton extends StatelessWidget {
  const _RequestPillButton({
    required this.label,
    required this.teamId,
    required this.onTap,
  });

  final String label;
  final String teamId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ContactTheme.requestPillBackground,
      borderRadius: BorderRadius.circular(9999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('team-search-request-$teamId'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: ContactTheme.brand,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
