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
import 'team_controllers.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/search_controls.dart';

/// The joined team list page.
///
/// Uses the same 60pt glass navigation header and 64pt avatar list rows as the
/// other contacts secondary pages (Search Group, group members, notifications).
class TeamListPage extends ConsumerWidget {
  const TeamListPage({super.key, this.selectMode = false});

  final bool selectMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ContactKitLocalizations.of(context)!;
    final teams = ref.watch(teamListProvider);
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            ContactSearchHeader(
              title: localizations.myGroupsTitle,
              onBack: () => _goBack(context),
              backButtonKey: const ValueKey('team-list-back'),
            ),
            Expanded(
              child: teams.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(localizations.loadFailed),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => ref.invalidate(teamListProvider),
                        child: Text(localizations.retry),
                      ),
                    ],
                  ),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Text(
                        localizations.emptyTeams,
                        style: TextStyle(color: ContactTheme.secondaryText),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.only(
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final team = items[index];
                      return _TeamRow(
                        team: team,
                        onTap: () => _onTap(context, ref, team),
                        onProfile: () => context.pushNamed(
                          UIKitRouteNames.contactTeamProfile,
                          queryParameters: {
                            UIKitRouteParams.teamId: team.teamId,
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _onTap(
    BuildContext context,
    WidgetRef ref,
    TeamSummary team,
  ) async {
    if (selectMode) {
      context.pop<String>(team.teamId);
      return;
    }
    final conversationId = await ref
        .read(conversationIdServiceProvider)
        .teamConversationId(team.teamId);
    if (conversationId == null || !context.mounted) {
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

class _TeamRow extends StatelessWidget {
  const _TeamRow({
    required this.team,
    required this.onTap,
    required this.onProfile,
  });

  final TeamSummary team;
  final VoidCallback onTap;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return InkWell(
      key: ValueKey('team-list-item-${team.teamId}'),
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
                height: 64,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: ContactTheme.divider),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ContactTheme.primaryText,
                          fontSize: 15,
                          height: 22 / 15,
                        ),
                      ),
                    ),
                    IconButton(
                      key: ValueKey('team-list-profile-${team.teamId}'),
                      tooltip: localizations.teamProfileTitle,
                      onPressed: onProfile,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 32,
                        minHeight: 32,
                      ),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.info_outline,
                        size: 20,
                        color: ContactTheme.rowChevron,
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
