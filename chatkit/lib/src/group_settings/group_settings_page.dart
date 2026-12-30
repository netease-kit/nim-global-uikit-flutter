// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../avatar.dart';
import '../chat_theme.dart';
import '../conversation_id.dart';
import '../figma_circle_button.dart';
import '../group_settings/group_settings_saver.dart';
import '../group_settings/widgets/group_intro_text.dart';
import '../group_settings/widgets/member_strip.dart';
import '../group_settings/widgets/group_settings_menu.dart';
import '../group_settings/widgets/settings_card.dart';
import '../../l10n/generated/chatkit_localizations.dart';
import '../settings/pill_switch.dart';
import '../settings/settings_row.dart';
import 'edit_group_avatar_page.dart';
import 'edit_group_intro_page.dart';
import 'edit_group_name_page.dart';
import 'edit_my_nickname_page.dart';
import 'group_permission_page.dart';

/// Group settings home page.
///
/// Figma `23617-8416`: a profile header followed by Members, Setting,
/// My Setting, Permission and the danger action card.
class GroupSettingsPage extends ConsumerStatefulWidget {
  const GroupSettingsPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<GroupSettingsPage> createState() => _GroupSettingsPageState();
}

class _GroupSettingsPageState extends ConsumerState<GroupSettingsPage> {
  final Set<String> _pending = <String>{};
  final GlobalKey _moreAnchorKey = GlobalKey();
  bool _muted = false;
  bool _pinned = false;
  ConversationKind? _kind;
  bool? _muteAllOverride;
  bool _conversationLoaded = false;
  bool _closing = false;

  String get _teamId => conversationTargetId(widget.conversationId);

  @override
  void initState() {
    super.initState();
    _loadConversationState();
  }

  Future<void> _loadConversationState() async {
    try {
      final repository = ref.read(conversationRepositoryProvider);
      final muted = await repository.isMuted(widget.conversationId);
      final summary = await repository.loadConversation(widget.conversationId);
      if (!mounted) return;
      setState(() {
        _muted = muted;
        _pinned = summary?.pinned ?? false;
        _kind = summary?.kind;
        _conversationLoaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _conversationLoaded = true);
    }
  }

  Future<void> _run(String key, Future<void> Function() action) async {
    if (_pending.contains(key)) return;
    setState(() => _pending.add(key));
    try {
      await action();
    } finally {
      if (mounted) setState(() => _pending.remove(key));
    }
  }

  void _showFailure() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ChatKitLocalizations.of(context)!.operationFailed),
      ),
    );
  }

  void _onTeamGone(int code) {
    final l10n = ChatKitLocalizations.of(context)!;
    _closeStack(
      code == teamNotExistCode ? l10n.groupDismissed : l10n.groupRemoved,
    );
  }

  void _closeStack(String? message) {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).popUntil((route) => route.isFirst);
    if (message == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirm(String title, String message) async {
    final l10n = ChatKitLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(
                l10n.confirm,
                style: TextStyle(color: ChatTheme.danger),
              ),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _leaveOrDismiss(TeamSettings settings) async {
    final l10n = ChatKitLocalizations.of(context)!;
    final isDismiss = settings.isOwner;
    final confirmed =
        await _confirm('', isDismiss ? l10n.disbandGroup : l10n.leaveGroup);
    if (!confirmed || !mounted) return;
    final ok = await saveTeamSetting(
      context,
      ref,
      _teamId,
      (repository) => isDismiss
          ? repository.dismissTeam(_teamId)
          : repository.leaveTeam(_teamId),
      onTeamGone: _onTeamGone,
    );
    if (!ok) return;
    _closeStack(null);
  }

  Future<void> _showMoreMenu(TeamSettings settings) async {
    final l10n = ChatKitLocalizations.of(context)!;
    final anchorBox =
        _moreAnchorKey.currentContext?.findRenderObject() as RenderBox?;
    final overlayBox =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (anchorBox == null || overlayBox == null) return;

    final anchorOffset = anchorBox.localToGlobal(
      Offset.zero,
      ancestor: overlayBox,
    );
    final top = anchorOffset.dy + anchorBox.size.height + 2;
    final right =
        overlayBox.size.width - anchorOffset.dx - anchorBox.size.width;

    void openEditor(Widget page) {
      Navigator.of(context).pop();
      _openEditor(page);
    }

    final items = <Widget>[
      GroupSettingsMenuItem(
        key: const ValueKey('group-settings-edit-name'),
        asset: 'settings_edit_name.svg',
        label: l10n.editName,
        onTap: () => openEditor(
          EditGroupNamePage(conversationId: widget.conversationId),
        ),
      ),
      if (settings.supportsIntro)
        GroupSettingsMenuItem(
          key: const ValueKey('group-settings-edit-description'),
          asset: 'settings_edit_description.svg',
          label: l10n.editDescription,
          onTap: () => openEditor(
            EditGroupIntroPage(conversationId: widget.conversationId),
          ),
        ),
    ];

    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned(
                top: top,
                right: right,
                child: GroupSettingsMenu(items: items),
              ),
            ],
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  Future<void> _openPinnedList() async {
    final messageId = await context.pushNamed<String>(
      UIKitRouteNames.chatPin,
      queryParameters: {
        UIKitRouteParams.conversationId: widget.conversationId,
      },
    );
    if (messageId != null && mounted) {
      context.pop<String>(messageId);
    }
  }

  void _openEditor(Widget page) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  /// Opens the multi-select contact picker and invites the chosen accounts.
  ///
  /// Mirrors the domestic group member page: members (and the current
  /// account) are excluded from the picker and the remaining capacity caps
  /// the selection count.
  Future<void> _inviteMembers(TeamSettings settings) async {
    if (_pending.contains('invite') ||
        !settings.canInvite ||
        !settings.canAddMembers) {
      return;
    }
    await _run('invite', () async {
      // Make sure the full roster is loaded so every existing member is
      // filtered out of the picker, even when the entry was tapped while the
      // member snapshot was still loading.
      final TeamMemberSnapshot snapshot;
      try {
        snapshot = await ref.read(teamMemberSnapshotProvider(_teamId).future);
      } catch (_) {
        _showFailure();
        return;
      }
      if (!mounted) return;
      final excluded = <String>{
        for (final member in snapshot.members) member.accountId,
      };
      final accountId = ref.read(currentAccountIdProvider);
      if (accountId != null && accountId.isNotEmpty) {
        excluded.add(accountId);
      }
      final remaining = teamMemberLimit - settings.memberCount;
      if (remaining <= 0) return;

      final result = await context.pushNamed<ContactSelectionResult>(
        UIKitRouteNames.contactSelector,
        queryParameters: {
          UIKitRouteParams.mode: ContactSelectorMode.multiple.name,
          UIKitRouteParams.tabs: ContactSelectorTabs.friends.name,
          UIKitRouteParams.presentation:
              ContactSelectorPresentation.groupMemberAdd.name,
          UIKitRouteParams.maxSelection: '$remaining',
          if (excluded.isNotEmpty)
            UIKitRouteParams.excluded: excluded.join(','),
        },
      );
      if (result == null || result.accountIds.isEmpty || !mounted) return;
      final ok = await saveTeamSetting(
        context,
        ref,
        _teamId,
        (repository) => repository.inviteMembers(_teamId, result.accountIds),
        onTeamGone: _onTeamGone,
      );
      if (!ok) return;
      ref.invalidate(teamMemberSnapshotProvider(_teamId));
      ref.invalidate(teamManagementSnapshotProvider(_teamId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ChatKitLocalizations.of(context)!;
    ref.listen(teamSettingsEventsProvider(_teamId), (previous, next) {
      final event = next.valueOrNull;
      if (event == null) return;
      switch (event.type) {
        case TeamSettingsEventType.dismissed:
          _closeStack(l10n.groupDismissed);
        case TeamSettingsEventType.selfRemoved:
          _closeStack(l10n.groupRemoved);
        case TeamSettingsEventType.updated:
          if (mounted && _muteAllOverride != null) {
            setState(() => _muteAllOverride = null);
          }
          ref.invalidate(teamSettingsProvider(_teamId));
      }
    });

    final async = ref.watch(teamSettingsProvider(_teamId));
    return Scaffold(
      backgroundColor: ChatTheme.groupPageBackground,
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(teamSettingsProvider(_teamId)),
            child: Text(l10n.operationFailed),
          ),
        ),
        data: (settings) => _buildBody(settings, l10n),
      ),
    );
  }

  /// Height of the Figma `23613-13153` backdrop below the status bar.
  static const double _headerImageHeight = 195;

  Widget _buildBody(TeamSettings settings, ChatKitLocalizations l10n) {
    final padding = MediaQuery.paddingOf(context);
    return SafeArea(
      top: false,
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHeaderBackdrop(settings, padding.top),
          ),
          if (settings.supportsIntro && (settings.intro?.isNotEmpty ?? false))
            SliverToBoxAdapter(child: _buildIntro(settings, l10n)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 12, 12, 20 + padding.bottom),
              child: Column(
                children: [
                  _buildMembersCard(settings, l10n),
                  const SizedBox(height: 12),
                  _buildSettingCard(settings, l10n),
                  if (settings.supportsNickname) ...[
                    const SizedBox(height: 12),
                    _buildMySettingCard(settings, l10n),
                  ],
                  const SizedBox(height: 12),
                  _buildPermissionCard(settings, l10n),
                  const SizedBox(height: 12),
                  DangerCard(
                    label: settings.isOwner
                        ? l10n.disbandGroup
                        : settings.kind == TeamKind.discussion
                            ? l10n.leaveDiscussionGroup
                            : l10n.leaveGroup,
                    onTap: () => _leaveOrDismiss(settings),
                  ),
                ],
              ),
            ),
          ),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: SizedBox.expand(),
          ),
        ],
      ),
    );
  }

  /// The Figma `23613-13153` header: the wavy backdrop spans the status bar,
  /// navigation row and profile row, while the introduction sits below it on
  /// the page canvas. `23635-13179` uses the same backdrop when the menu is
  /// open.
  Widget _buildHeaderBackdrop(TeamSettings settings, double topInset) {
    return SizedBox(
      height: topInset + _headerImageHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/backgrounds/group_settings_background.png',
            key: const ValueKey('group-settings-background'),
            package: 'chatkit',
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          ),
          Padding(
            padding: EdgeInsets.only(top: topInset),
            child: Column(
              children: [
                _buildNav(settings),
                _buildProfileRow(settings),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNav(TeamSettings settings) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FigmaCircleButton(
              key: const ValueKey('group-settings-back'),
              asset: 'chat_back.svg',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            KeyedSubtree(
              key: _moreAnchorKey,
              child: FigmaCircleButton(
                key: const ValueKey('group-settings-more'),
                asset: 'chat_more.svg',
                onPressed: () => _showMoreMenu(settings),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileRow(TeamSettings settings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: SizedBox(
        height: 120,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              GestureDetector(
                key: const ValueKey('group-settings-avatar'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _openEditor(
                  EditGroupAvatarPage(
                    conversationId: widget.conversationId,
                  ),
                ),
                child: ChatAvatar(
                  title: settings.name,
                  avatarUrl: settings.avatarUrl,
                  size: 80,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  settings.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: ChatTheme.incomingText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIntro(TeamSettings settings, ChatKitLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: GroupIntroText(
        key: const ValueKey('group-settings-intro'),
        text: settings.intro!,
        moreLabel: l10n.more,
      ),
    );
  }

  /// The Figma card padding: 8pt top/bottom and 12pt left/right.
  static const _cardPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 8,
  );

  Widget _chevron() {
    return Icon(
      Icons.chevron_right,
      size: 18,
      color: ChatTheme.secondaryText,
    );
  }

  /// One 56pt Figma row with no horizontal inset because the card owns the
  /// 12pt gutters.
  Widget _settingsRow({
    Key? key,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return SettingsRow(
      key: key,
      title: title,
      trailing: trailing,
      onTap: onTap,
      height: 56,
      padding: EdgeInsets.zero,
      titleStyle: TextStyle(
        fontSize: 15,
        height: 1.5,
        color: ChatTheme.incomingText,
      ),
    );
  }

  Widget _buildMembersCard(TeamSettings settings, ChatKitLocalizations l10n) {
    final memberState = ref.watch(teamMemberSnapshotProvider(_teamId));
    final snapshotCount = memberState.valueOrNull?.members.length;
    final memberCount = snapshotCount != null && snapshotCount > 0
        ? snapshotCount
        : settings.memberCount;
    return SettingsCard(
      title: l10n.groupMembersTitle,
      padding: _cardPadding,
      showRowDividers: false,
      onTitleTap: () => context.pushNamed(
        UIKitRouteNames.teamMembers,
        queryParameters: {UIKitRouteParams.teamId: _teamId},
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.groupMemberCount(memberCount),
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: ChatTheme.groupValueText,
            ),
          ),
          const SizedBox(width: 4),
          _chevron(),
        ],
      ),
      children: [
        memberState.when(
          loading: () =>
              _buildMemberStrip(settings, l10n, const <TeamMemberBrief>[]),
          error: (error, stackTrace) =>
              _buildMemberStrip(settings, l10n, const <TeamMemberBrief>[]),
          data: (snapshot) => _buildMemberStrip(
            settings,
            l10n,
            snapshot.members
                .take(4)
                .map(
                  (member) => TeamMemberBrief(
                    accountId: member.accountId,
                    name: member.title,
                    avatarUrl: member.avatarUrl,
                  ),
                )
                .toList(growable: false),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberStrip(
    TeamSettings settings,
    ChatKitLocalizations l10n,
    List<TeamMemberBrief> members,
  ) {
    return MemberStrip(
      members: members,
      addLabel: l10n.add,
      canAdd: settings.canInvite &&
          settings.canAddMembers &&
          !_pending.contains('invite'),
      onAdd: () => _inviteMembers(settings),
    );
  }

  Widget _buildSettingCard(TeamSettings settings, ChatKitLocalizations l10n) {
    return SettingsCard(
      title: l10n.settingTitle,
      padding: _cardPadding,
      showRowDividers: false,
      children: [
        _settingsRow(
          title: l10n.mark,
          onTap: _openPinnedList,
          trailing: _chevron(),
        ),
        _settingsRow(
          title: l10n.history,
          onTap: () async {
            final messageId = await context.pushNamed<String>(
              UIKitRouteNames.chatSearch,
              queryParameters: {
                UIKitRouteParams.conversationId: widget.conversationId,
              },
            );
            if (messageId != null && mounted) {
              context.pop<String>(messageId);
            }
          },
          trailing: _chevron(),
        ),
        _settingsRow(
          title: l10n.notifications,
          trailing: PillSwitch(
            compact: true,
            value: !_muted,
            busy: !_conversationLoaded || _pending.contains('muted'),
            onChanged: (enabled) => _run('muted', () async {
              try {
                await ref.read(conversationRepositoryProvider).setMuted(
                      widget.conversationId,
                      !enabled,
                      kind: _kind,
                    );
                if (mounted) setState(() => _muted = !enabled);
              } catch (_) {
                _showFailure();
              }
            }),
          ),
        ),
        _settingsRow(
          title: l10n.pinChat,
          trailing: PillSwitch(
            compact: true,
            value: _pinned,
            busy: !_conversationLoaded || _pending.contains('pinned'),
            onChanged: (enabled) => _run('pinned', () async {
              try {
                await ref
                    .read(conversationRepositoryProvider)
                    .setPinned(widget.conversationId, enabled);
                if (mounted) setState(() => _pinned = enabled);
              } catch (_) {
                _showFailure();
              }
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildMySettingCard(
    TeamSettings settings,
    ChatKitLocalizations l10n,
  ) {
    return SettingsCard(
      title: l10n.mySettingTitle,
      padding: _cardPadding,
      showRowDividers: false,
      children: [
        if (settings.supportsNickname)
          _settingsRow(
            title: l10n.myNicknameInGroup,
            onTap: () => _openEditor(
              EditMyNicknamePage(conversationId: widget.conversationId),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (settings.myNickname != null) ...[
                  Text(
                    settings.myNickname!,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.5,
                      color: ChatTheme.groupValueText,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                _chevron(),
              ],
            ),
          ),
        if (settings.canMuteAll && settings.supportsNickname)
          _settingsRow(
            title: l10n.groupMute,
            trailing: PillSwitch(
              compact: true,
              value: _muteAllOverride ?? settings.muteAllMembers,
              busy: _pending.contains('muteAll'),
              onChanged: (enabled) => _run('muteAll', () async {
                final ok = await saveTeamSetting(
                  context,
                  ref,
                  _teamId,
                  (repository) => repository.setMuteAll(_teamId, enabled),
                  onTeamGone: _onTeamGone,
                  invalidate: false,
                );
                if (!ok) {
                  _showFailure();
                  return;
                }
                if (mounted) {
                  setState(() => _muteAllOverride = enabled);
                }
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildPermissionCard(
    TeamSettings settings,
    ChatKitLocalizations l10n,
  ) {
    Widget scopeRow({
      Key? key,
      required String title,
      required String value,
      required GroupPermissionScope scope,
    }) {
      return _settingsRow(
        key: key,
        title: title,
        onTap: settings.canManagePermission
            ? () => showGroupPermissionSheet(
                  context: context,
                  ref: ref,
                  conversationId: widget.conversationId,
                  scope: scope,
                  settings: settings,
                  onTeamGone: _onTeamGone,
                )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: ChatTheme.groupValueText,
              ),
            ),
            if (settings.canManagePermission) ...[
              const SizedBox(width: 12),
              _chevron(),
            ],
          ],
        ),
      );
    }

    return SettingsCard(
      title: l10n.permissionTitle,
      padding: _cardPadding,
      showRowDividers: false,
      onTitleTap: () => context.pushNamed(
        UIKitRouteNames.teamManagement,
        queryParameters: {UIKitRouteParams.teamId: _teamId},
      ),
      children: [
        if (settings.kind == TeamKind.advanced && settings.canManagePermission)
          _settingsRow(
            key: const ValueKey('group-settings-administrator'),
            title: l10n.administrator,
            trailing: _chevron(),
            onTap: () => context.pushNamed(
              UIKitRouteNames.teamManagers,
              queryParameters: {UIKitRouteParams.teamId: _teamId},
            ),
          ),
        scopeRow(
          key: const ValueKey('group-settings-invite-others'),
          title: l10n.inviteOthers,
          value: settings.inviteScope == TeamInviteScope.everyone
              ? l10n.everyone
              : l10n.admins,
          scope: GroupPermissionScope.invite,
        ),
        scopeRow(
          key: const ValueKey('group-settings-edit-group-info'),
          title: l10n.editGroupInfo,
          value: settings.updateInfoScope == TeamUpdateScope.everyone
              ? l10n.everyone
              : l10n.admins,
          scope: GroupPermissionScope.updateInfo,
        ),
        if (settings.canManagePermission)
          _settingsRow(
            title: l10n.requireInviteeConsent,
            trailing: PillSwitch(
              compact: true,
              value: settings.requireInviteeConsent,
              busy: _pending.contains('consent'),
              onChanged: (enabled) => _run('consent', () async {
                final ok = await saveTeamSetting(
                  context,
                  ref,
                  _teamId,
                  (repository) =>
                      repository.setRequireInviteeConsent(_teamId, enabled),
                  onTeamGone: _onTeamGone,
                );
                if (!ok) _showFailure();
              }),
            ),
          ),
      ],
    );
  }
}
