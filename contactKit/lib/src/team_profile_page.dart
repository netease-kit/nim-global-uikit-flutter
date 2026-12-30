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
import 'widgets/glass_controls.dart';
import 'widgets/profile_background.dart';

/// The group profile page, also used as the group application page.
///
/// It follows Figma node `24087-14321` (group information and owner) and the
/// full `24087-14315` board: a glass back button, the shared blurred hero
/// background, an 80pt group avatar with the name and group ID, the intro,
/// a gray content panel with the owner card, and a bottom primary action.
/// Groups the current account has not joined show `Join Group Request`;
/// joined groups show `Chat`.
class TeamProfilePage extends ConsumerStatefulWidget {
  const TeamProfilePage({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamProfilePage> createState() => _TeamProfilePageState();
}

class _TeamProfilePageState extends ConsumerState<TeamProfilePage> {
  bool _applying = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(teamProfileProvider(widget.teamId));
    return Scaffold(
      backgroundColor: ContactTheme.panelBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (ContactTheme.showProfileHeroBackground)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ContactProfileBackground(
                imageKey: ValueKey('team-profile-background-image'),
              ),
            ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _TeamProfileNavBar(onBack: () => _goBack(context)),
                Expanded(
                  child: profile.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) => _TeamProfileError(
                      onRetry: () =>
                          ref.invalidate(teamProfileProvider(widget.teamId)),
                    ),
                    data: (team) => _TeamProfileBody(
                      team: team,
                      applying: _applying,
                      onChat: _openChat,
                      onApply: _applyJoin,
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

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _openChat() async {
    final conversationId = await ref
        .read(conversationIdServiceProvider)
        .teamConversationId(widget.teamId);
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

  Future<void> _applyJoin() async {
    if (_applying) {
      return;
    }
    final localizations = ContactKitLocalizations.of(context)!;
    setState(() => _applying = true);
    try {
      final outcome =
          await ref.read(teamRepositoryProvider).applyJoinTeam(widget.teamId);
      if (!mounted) {
        return;
      }
      setState(() => _applying = false);
      if (outcome == TeamJoinOutcome.joined) {
        ref.invalidate(teamProfileProvider(widget.teamId));
        await _openChat();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.joinRequestSent)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _applying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.operationFailed)),
      );
    }
  }
}

class _TeamProfileNavBar extends StatelessWidget {
  const _TeamProfileNavBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: ContactGlassCircleButton(
            key: const ValueKey('team-profile-back'),
            icon: 'assets/icons/ic_profile_back.svg',
            onPressed: onBack,
            semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
          ),
        ),
      ),
    );
  }
}

class _TeamProfileBody extends ConsumerWidget {
  const _TeamProfileBody({
    required this.team,
    required this.applying,
    required this.onChat,
    required this.onApply,
  });

  final TeamProfile team;
  final bool applying;
  final VoidCallback onChat;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ContactKitLocalizations.of(context)!;
    final ownerId = team.ownerAccountId;
    final owner = ownerId == null || ownerId.isEmpty
        ? null
        : ref.watch(teamOwnerProvider(ownerId)).valueOrNull;
    final intro = team.intro;
    final showApply = !team.isJoined && team.isValid;
    final showChat = team.isJoined;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TeamProfileHeader(team: team),
                      if (intro != null && intro.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            intro,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ContactTheme.signatureText,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: ColoredBox(
                  color: ContactTheme.panelBackground,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (ownerId != null && ownerId.isNotEmpty)
                          _TeamOwnerCard(ownerId: ownerId, owner: owner),
                        if (!team.isValid && !team.isJoined) ...[
                          const SizedBox(height: 12),
                          Text(
                            localizations.groupInvalidMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: ContactTheme.secondaryText,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showApply || showChat)
          ColoredBox(
            key: const ValueKey('team-profile-action-bar'),
            color: ContactTheme.panelBackground,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 40),
              child: SizedBox(
                height: 40,
                width: double.infinity,
                child: FilledButton(
                  key: const ValueKey('team-profile-action'),
                  onPressed: showApply ? (applying ? null : onApply) : onChat,
                  style: FilledButton.styleFrom(
                    backgroundColor: ContactTheme.brand,
                    foregroundColor: ContactTheme.brandForeground,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 40),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                      letterSpacing: 0,
                    ),
                  ),
                  child: applying && showApply
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: ContactTheme.brandForeground,
                          ),
                        )
                      : Text(
                          showApply
                              ? localizations.joinGroupRequest
                              : localizations.chatButton,
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _TeamProfileHeader extends StatelessWidget {
  const _TeamProfileHeader({required this.team});

  final TeamProfile team;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return SizedBox(
      height: 120,
      child: Row(
        children: [
          ContactAvatar(
            accountId: team.teamId,
            title: team.name,
            avatarUrl: team.avatarUrl,
            size: 80,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  team.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                Text(
                  '${localizations.teamIdPrefix}${team.teamId}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.signatureText,
                    fontSize: 17,
                    height: 1.5,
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

class _TeamOwnerCard extends StatelessWidget {
  const _TeamOwnerCard({required this.ownerId, required this.owner});

  final String ownerId;
  final FriendProfile? owner;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final name = owner?.title ?? ownerId;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ContactTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              ContactAvatar(
                accountId: ownerId,
                title: name,
                avatarUrl: owner?.avatarUrl,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: ContactTheme.badgeBackground,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  child: Text(
                    localizations.groupOwner,
                    maxLines: 1,
                    style: TextStyle(
                      color: ContactTheme.brand,
                      fontSize: 13,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamProfileError extends StatelessWidget {
  const _TeamProfileError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(localizations.teamNotFound),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: Text(localizations.retry),
          ),
        ],
      ),
    );
  }
}
