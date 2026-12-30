// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lpinyin/lpinyin.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_selector_page.dart';
import 'contact_theme.dart';
import 'widgets/glass_controls.dart';
import 'widgets/contact_avatar.dart';

class TeamMembersPage extends ConsumerStatefulWidget {
  const TeamMembersPage({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamMembersPage> createState() => _TeamMembersPageState();
}

class _TeamMembersPageState extends ConsumerState<TeamMembersPage> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _busy = false;
  bool _closing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ContactKitLocalizations.of(context)!;
    ref.listen(teamManagementEventsProvider(widget.teamId), (previous, next) {
      final event = next.valueOrNull;
      if (event == null || !mounted) return;
      switch (event.type) {
        case TeamManagementEventType.dismissed:
          _closeWithMessage(
            _zh(context, '群已解散', 'Group was disbanded'),
          );
        case TeamManagementEventType.selfRemoved:
          _closeWithMessage(
            _zh(context, '你已不在该群中', 'You are no longer in this group'),
          );
        case TeamManagementEventType.membersChanged:
        case TeamManagementEventType.settingsChanged:
          ref.invalidate(teamMemberSnapshotProvider(widget.teamId));
          ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
          ref.invalidate(teamSettingsProvider(widget.teamId));
      }
    });
    final members = ref.watch(teamMemberSnapshotProvider(widget.teamId));
    final management = ref.watch(teamManagementSnapshotProvider(widget.teamId));
    final settings = ref.watch(teamSettingsProvider(widget.teamId)).valueOrNull;
    final canAdd =
        settings?.canInvite == true && settings?.canAddMembers == true;
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _MembersNavBar(
              title: l10n.members,
              onAdd: canAdd ? _inviteMembers : null,
            ),
            Expanded(
              child: management.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _ErrorState(
                  message: l10n.loadFailed,
                  retry: () => ref.invalidate(
                    teamManagementSnapshotProvider(widget.teamId),
                  ),
                ),
                data: (management) => Column(
                  children: [
                    _MembersSearchField(
                      controller: _searchController,
                      hintText: l10n.searchTitle,
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    if (_busy) const LinearProgressIndicator(minHeight: 2),
                    Expanded(
                      child: members.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => _ErrorState(
                          message: l10n.loadFailed,
                          retry: () => ref.invalidate(
                            teamMemberSnapshotProvider(widget.teamId),
                          ),
                        ),
                        data: (snapshot) {
                          final filtered = snapshot.members
                              .where((member) => member.matches(_query))
                              .toList(growable: false);
                          if (filtered.isEmpty) {
                            return _EmptyState(
                              message: _query.trim().isEmpty
                                  ? _zh(context, '暂无成员', 'No members')
                                  : l10n.noSearchResults,
                            );
                          }
                          return RefreshIndicator(
                            onRefresh: () async {
                              ref.invalidate(
                                teamMemberSnapshotProvider(widget.teamId),
                              );
                              await ref.read(
                                teamMemberSnapshotProvider(
                                  widget.teamId,
                                ).future,
                              );
                            },
                            child: ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.only(
                                bottom: MediaQuery.paddingOf(context).bottom,
                              ),
                              itemCount: filtered.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 4),
                              itemBuilder: (context, index) {
                                final member = filtered[index];
                                return _SwipeableMemberRow(
                                  key: ValueKey(
                                    'team-member-${member.accountId}',
                                  ),
                                  member: member,
                                  canRemove: !_busy &&
                                      _canRemove(
                                        management.myRole,
                                        member.role,
                                      ),
                                  onTap: () => context.pushNamed(
                                    UIKitRouteNames.contactProfile,
                                    queryParameters: {
                                      UIKitRouteParams.accountId:
                                          member.accountId,
                                    },
                                  ),
                                  onRemove: () => _removeMember(member),
                                );
                              },
                            ),
                          );
                        },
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

  bool _canRemove(TeamMemberRole? actor, TeamMemberRole target) {
    if (actor == null || target == TeamMemberRole.owner) return false;
    if (actor == TeamMemberRole.owner) return true;
    return actor == TeamMemberRole.admin && target == TeamMemberRole.member;
  }

  Future<void> _removeMember(TeamMember member) async {
    final confirmed = await _confirmRemove(member);
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(teamManagementRepositoryProvider)
          .removeMembers(widget.teamId, [member.accountId]);
      ref.invalidate(teamMemberSnapshotProvider(widget.teamId));
      ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
      ref.invalidate(teamSettingsProvider(widget.teamId));
    } on TeamManagementException catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirmRemove(TeamMember member) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x66000000),
      builder: (sheetContext) => _RemoveMemberSheet(member: member),
    );
    return result ?? false;
  }

  Future<void> _inviteMembers() async {
    final settings = ref.read(teamSettingsProvider(widget.teamId)).valueOrNull;
    if (settings == null || !settings.canInvite || !settings.canAddMembers) {
      return;
    }
    final members = ref
            .read(teamMemberSnapshotProvider(widget.teamId))
            .valueOrNull
            ?.members ??
        const <TeamMember>[];
    final excluded = <String>{
      for (final member in members) member.accountId,
    };
    final accountId = ref.read(currentAccountIdProvider);
    if (accountId != null && accountId.isNotEmpty) {
      excluded.add(accountId);
    }
    final remaining = teamMemberLimit - settings.memberCount;
    if (remaining <= 0) return;
    final result = await Navigator.of(context).push<ContactSelectionResult>(
      MaterialPageRoute<ContactSelectionResult>(
        builder: (_) => ContactSelectorPage(
          request: ContactSelectorRequest(
            mode: ContactSelectorMode.multiple,
            tabs: ContactSelectorTabs.friends,
            maxSelection: remaining,
            excludedAccountIds: excluded,
          ),
          presentation: ContactSelectorPresentation.groupMemberAdd,
        ),
      ),
    );
    if (result == null || result.accountIds.isEmpty || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(teamSettingsRepositoryProvider).inviteMembers(
            widget.teamId,
            result.accountIds,
          );
      ref.invalidate(teamMemberSnapshotProvider(widget.teamId));
      ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
      ref.invalidate(teamSettingsProvider(widget.teamId));
    } on TeamSettingsException catch (error) {
      _showError(error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _closeWithMessage(String message) {
    if (_closing || !mounted) return;
    _closing = true;
    if (context.canPop()) context.pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class TeamManagementPage extends ConsumerStatefulWidget {
  const TeamManagementPage({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamManagementPage> createState() => _TeamManagementPageState();
}

class _TeamManagementPageState extends ConsumerState<TeamManagementPage> {
  bool _busy = false;
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = ContactKitLocalizations.of(context)!;
    ref.listen(teamManagementEventsProvider(widget.teamId), (previous, next) {
      final event = next.valueOrNull;
      if (event == null || !mounted) return;
      if (event.type == TeamManagementEventType.dismissed ||
          event.type == TeamManagementEventType.selfRemoved) {
        _closeWithMessage(
          event.type == TeamManagementEventType.dismissed
              ? _zh(context, '群已解散', 'Group was disbanded')
              : _zh(context, '你已不在该群中', 'You are no longer in this group'),
        );
      } else {
        ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
      }
    });
    final async = ref.watch(teamManagementSnapshotProvider(widget.teamId));
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      appBar: AppBar(title: Text(_zh(context, '群管理', 'Group management'))),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorState(
          message: l10n.loadFailed,
          retry: () =>
              ref.invalidate(teamManagementSnapshotProvider(widget.teamId)),
        ),
        data: (snapshot) => snapshot.kind != TeamKind.advanced
            ? const _UnsupportedTeamState()
            : ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  _SectionCard(
                    children: [
                      ListTile(
                        title: Text(_zh(context, '群成员', 'Group members')),
                        trailing: Text('${snapshot.memberCount}'),
                        onTap: () => context.pushNamed(
                          UIKitRouteNames.teamMembers,
                          queryParameters: {
                            UIKitRouteParams.teamId: widget.teamId
                          },
                        ),
                      ),
                      if (snapshot.canManageManagers)
                        ListTile(
                          title: Text(_zh(context, '管理员', 'Administrators')),
                          subtitle: Text(
                            '${snapshot.managerAccountIds.length}/${snapshot.managerLimit}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.pushNamed(
                            UIKitRouteNames.teamManagers,
                            queryParameters: {
                              UIKitRouteParams.teamId: widget.teamId
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    children: [
                      _ScopeRow(
                        title: _zh(context, '邀请入群权限', 'Invite permission'),
                        value: snapshot.inviteScope == TeamInviteScope.everyone
                            ? _zh(context, '全体成员', 'Everyone')
                            : _zh(context, '仅群主和管理员',
                                'Owners and administrators'),
                        enabled: snapshot.canEditInviteScope,
                        onTap: () => _chooseInviteScope(snapshot),
                      ),
                      _ScopeRow(
                        title: _zh(context, '编辑群资料权限', 'Edit group profile'),
                        value:
                            snapshot.updateInfoScope == TeamUpdateScope.everyone
                                ? _zh(context, '全体成员', 'Everyone')
                                : _zh(context, '仅群主和管理员',
                                    'Owners and administrators'),
                        enabled: snapshot.canEditUpdateInfoScope,
                        onTap: () => _chooseUpdateScope(snapshot),
                      ),
                      if (snapshot.capabilities.canConfigureJoinApproval)
                        _ScopeRow(
                          title: _zh(context, '入群需审批', 'Join approval'),
                          value: snapshot.requireInviteeConsent
                              ? _zh(context, '开启', 'Enabled')
                              : _zh(context, '关闭', 'Disabled'),
                          enabled: snapshot.canEditJoinSettings,
                          onTap: () => _toggleApproval(snapshot),
                        ),
                      if (snapshot.capabilities.canConfigureJoinMode)
                        _ScopeRow(
                          title: _zh(context, '加群需验证', 'Join verification'),
                          value: _joinModeLabel(
                              context, snapshot.capabilities.joinMode),
                          enabled: snapshot.canEditJoinSettings,
                          onTap: () => _chooseJoinMode(snapshot),
                        ),
                    ],
                  ),
                  if (_busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _chooseInviteScope(TeamManagementSnapshot snapshot) async {
    final value = await _choose<TeamInviteScope>(
      _zh(context, '邀请入群权限', 'Invite permission'),
      TeamInviteScope.values,
      snapshot.inviteScope,
      (value) => value == TeamInviteScope.everyone
          ? _zh(context, '全体成员', 'Everyone')
          : _zh(context, '仅群主和管理员', 'Owners and administrators'),
    );
    if (value == null || value == snapshot.inviteScope) return;
    await _write(() => ref
        .read(teamManagementRepositoryProvider)
        .setInviteScope(widget.teamId, value));
  }

  Future<void> _chooseUpdateScope(TeamManagementSnapshot snapshot) async {
    final value = await _choose<TeamUpdateScope>(
      _zh(context, '编辑群资料权限', 'Edit group profile'),
      TeamUpdateScope.values,
      snapshot.updateInfoScope,
      (value) => value == TeamUpdateScope.everyone
          ? _zh(context, '全体成员', 'Everyone')
          : _zh(context, '仅群主和管理员', 'Owners and administrators'),
    );
    if (value == null || value == snapshot.updateInfoScope) return;
    await _write(() => ref
        .read(teamManagementRepositoryProvider)
        .setUpdateInfoScope(widget.teamId, value));
  }

  Future<void> _toggleApproval(TeamManagementSnapshot snapshot) async {
    await _write(() =>
        ref.read(teamManagementRepositoryProvider).setRequireInviteeConsent(
              widget.teamId,
              !snapshot.requireInviteeConsent,
            ));
  }

  Future<void> _chooseJoinMode(TeamManagementSnapshot snapshot) async {
    final value = await _choose<TeamJoinMode>(
      _zh(context, '加群需验证', 'Join verification'),
      TeamJoinMode.values
          .where((value) => value != TeamJoinMode.unknown)
          .toList(),
      snapshot.capabilities.joinMode,
      (value) => _joinModeLabel(context, value),
    );
    if (value == null || value == snapshot.capabilities.joinMode) return;
    await _write(() => ref
        .read(teamManagementRepositoryProvider)
        .setJoinMode(widget.teamId, value));
  }

  Future<T?> _choose<T>(
    String title,
    List<T> values,
    T current,
    String Function(T) label,
  ) {
    return showModalBottomSheet<T>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            for (final value in values)
              ListTile(
                title: Text(label(value)),
                trailing: Icon(
                  value == current
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: value == current
                      ? ContactTheme.online
                      : ContactTheme.secondaryText,
                ),
                onTap: () => Navigator.of(context).pop(value),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _write(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
    } on TeamManagementException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _closeWithMessage(String message) {
    if (_closing || !mounted) return;
    _closing = true;
    if (context.canPop()) context.pop();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class TeamManagersPage extends ConsumerStatefulWidget {
  const TeamManagersPage({super.key, required this.teamId});

  final String teamId;

  @override
  ConsumerState<TeamManagersPage> createState() => _TeamManagersPageState();
}

class _TeamManagersPageState extends ConsumerState<TeamManagersPage> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _busy = false;
  bool _closing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ContactKitLocalizations.of(context)!;
    ref.listen(teamManagementEventsProvider(widget.teamId), (previous, next) {
      final event = next.valueOrNull;
      if (event == null || !mounted) return;
      switch (event.type) {
        case TeamManagementEventType.dismissed:
          _closeWithMessage(
            _zh(context, '群已解散', 'Group was disbanded'),
          );
        case TeamManagementEventType.selfRemoved:
          _closeWithMessage(
            _zh(context, '你已不在该群中', 'You are no longer in this group'),
          );
        case TeamManagementEventType.membersChanged:
        case TeamManagementEventType.settingsChanged:
          ref.invalidate(teamMemberSnapshotProvider(widget.teamId));
          ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
          ref.invalidate(teamSettingsProvider(widget.teamId));
      }
    });
    final management = ref.watch(teamManagementSnapshotProvider(widget.teamId));
    final members = ref.watch(teamMemberSnapshotProvider(widget.teamId));
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _ManagementNavBar(
              backKey: const ValueKey('team-managers-back'),
              title: _zh(context, '管理员', 'Administrator'),
            ),
            _MembersSearchField(
              controller: _searchController,
              hintText: l10n.searchTitle,
              onChanged: (value) => setState(() => _query = value),
            ),
            if (_busy) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: management.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _ErrorState(
                  message: l10n.loadFailed,
                  retry: () => ref.invalidate(
                    teamManagementSnapshotProvider(widget.teamId),
                  ),
                ),
                data: (management) {
                  if (management.kind != TeamKind.advanced) {
                    return const _UnsupportedTeamState();
                  }
                  return members.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => _ErrorState(
                      message: l10n.loadFailed,
                      retry: () => ref.invalidate(
                        teamMemberSnapshotProvider(widget.teamId),
                      ),
                    ),
                    data: (snapshot) {
                      final managers = snapshot.members
                          .where((member) =>
                              member.role == TeamMemberRole.owner ||
                              member.role == TeamMemberRole.admin)
                          .where((member) => member.matches(_query))
                          .toList()
                        ..sort(_compareManagers);
                      final canManage = management.canManageManagers;
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.paddingOf(context).bottom,
                        ),
                        children: [
                          if (canManage)
                            _AddManagerRow(
                              onTap:
                                  _busy ? null : () => _addManager(management),
                            ),
                          if (managers.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 80),
                              child: _EmptyState(
                                message: _query.trim().isEmpty
                                    ? _zh(context, '暂无管理员', 'No administrators')
                                    : l10n.noSearchResults,
                              ),
                            )
                          else
                            for (final member in managers)
                              _ManagerRow(
                                member: member,
                                canRemove: canManage,
                                onRemove: () => _removeManager(member),
                              ),
                        ],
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

  int _compareManagers(TeamMember a, TeamMember b) {
    final role = a.role.sortOrder.compareTo(b.role.sortOrder);
    if (role != 0) return role;
    return a.title.toLowerCase().compareTo(b.title.toLowerCase());
  }

  Future<void> _addManager(TeamManagementSnapshot management) async {
    if (!management.canManageManagers) return;
    final remaining =
        management.managerLimit - management.managerAccountIds.length;
    if (remaining <= 0) {
      _showMessage(
        _zh(context, '已达到管理员上限', 'Administrator limit reached'),
      );
      return;
    }
    final members = ref
            .read(teamMemberSnapshotProvider(widget.teamId))
            .valueOrNull
            ?.members ??
        const <TeamMember>[];
    final ownerIds = members
        .where((member) => member.role == TeamMemberRole.owner)
        .map((member) => member.accountId)
        .toList(growable: false);
    final selected = await context.pushNamed<List<String>>(
      UIKitRouteNames.teamMemberPicker,
      queryParameters: {
        UIKitRouteParams.teamId: widget.teamId,
        UIKitRouteParams.maxSelection: '$remaining',
        UIKitRouteParams.excluded: ownerIds.join(','),
      },
    );
    if (selected == null || selected.isEmpty || !mounted) return;
    await _write(
      () => ref
          .read(teamManagementRepositoryProvider)
          .addManagers(widget.teamId, selected),
    );
  }

  Future<void> _removeManager(TeamMember member) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x66000000),
      builder: (sheetContext) => _RemoveManagerSheet(member: member),
    );
    if (confirmed != true || !mounted) return;
    await _write(
      () => ref
          .read(teamManagementRepositoryProvider)
          .removeManagers(widget.teamId, [member.accountId]),
    );
  }

  Future<void> _write(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(teamMemberSnapshotProvider(widget.teamId));
      ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
      ref.invalidate(teamSettingsProvider(widget.teamId));
    } on TeamManagementException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _closeWithMessage(String message) {
    if (_closing || !mounted) return;
    _closing = true;
    if (context.canPop()) context.pop();
    _showMessage(message);
  }
}

class TeamMemberPickerPage extends ConsumerStatefulWidget {
  const TeamMemberPickerPage({
    super.key,
    required this.teamId,
    this.maxSelection = 10,
    this.excludedAccountIds = const <String>{},
  });

  final String teamId;
  final int maxSelection;
  final Set<String> excludedAccountIds;

  @override
  ConsumerState<TeamMemberPickerPage> createState() =>
      _TeamMemberPickerPageState();
}

class _TeamMemberPickerPageState extends ConsumerState<TeamMemberPickerPage> {
  final _searchController = TextEditingController();
  final _selected = <String>{};
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ContactKitLocalizations.of(context)!;
    ref.listen(teamManagementEventsProvider(widget.teamId), (previous, next) {
      final event = next.valueOrNull;
      if (event == null || !mounted) return;
      if (event.type == TeamManagementEventType.dismissed ||
          event.type == TeamManagementEventType.selfRemoved) {
        if (context.canPop()) context.pop();
        return;
      }
      if (event.type == TeamManagementEventType.membersChanged ||
          event.type == TeamManagementEventType.settingsChanged) {
        ref.invalidate(teamMemberSnapshotProvider(widget.teamId));
        ref.invalidate(teamManagementSnapshotProvider(widget.teamId));
      }
    });
    final management = ref.watch(teamManagementSnapshotProvider(widget.teamId));
    final members = ref.watch(teamMemberSnapshotProvider(widget.teamId));
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _ManagementNavBar(
              backKey: const ValueKey('team-picker-back'),
              title: _zh(context, '选择', 'Select'),
              trailing: ContactGlassPillButton(
                key: const ValueKey('team-picker-done'),
                label: l10n.done,
                onPressed: _selected.isEmpty ? null : _submit,
              ),
            ),
            _MembersSearchField(
              controller: _searchController,
              hintText: l10n.searchTitle,
              onChanged: (value) => setState(() => _query = value),
            ),
            Expanded(
              child: management.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => _ErrorState(
                  message: l10n.loadFailed,
                  retry: () => ref.invalidate(
                    teamManagementSnapshotProvider(widget.teamId),
                  ),
                ),
                data: (management) {
                  if (management.kind != TeamKind.advanced) {
                    return const _UnsupportedTeamState();
                  }
                  final managerIds = management.managerAccountIds.toSet();
                  return members.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => _ErrorState(
                      message: l10n.loadFailed,
                      retry: () => ref.invalidate(
                        teamMemberSnapshotProvider(widget.teamId),
                      ),
                    ),
                    data: (snapshot) {
                      final candidates = snapshot.members
                          .where((member) =>
                              member.role != TeamMemberRole.owner &&
                              !widget.excludedAccountIds
                                  .contains(member.accountId))
                          .where((member) => member.matches(_query))
                          .toList(growable: false);
                      if (candidates.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 80),
                          child: _EmptyState(
                            message: _query.trim().isEmpty
                                ? l10n.noSelectableContacts
                                : l10n.noSearchResults,
                          ),
                        );
                      }
                      final grouped = <String, List<TeamMember>>{};
                      for (final member in candidates) {
                        grouped
                            .putIfAbsent(_letterFor(member.title), () => [])
                            .add(member);
                      }
                      final letters = grouped.keys.toList()
                        ..sort((a, b) {
                          if (a == '#') return 1;
                          if (b == '#') return -1;
                          return a.compareTo(b);
                        });
                      for (final list in grouped.values) {
                        list.sort((a, b) => a.title.toLowerCase().compareTo(
                              b.title.toLowerCase(),
                            ));
                      }
                      return ListView(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.paddingOf(context).bottom,
                        ),
                        children: [
                          for (final letter in letters) ...[
                            _PickerSectionHeader(letter: letter),
                            for (final member in grouped[letter]!)
                              _MemberPickerRow(
                                member: member,
                                selected: _selected.contains(member.accountId),
                                enabled: !_isDisabled(member, managerIds),
                                onTap: () => _toggle(member),
                              ),
                          ],
                        ],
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

  bool _isDisabled(TeamMember member, Set<String> managerIds) {
    return member.role == TeamMemberRole.admin ||
        member.role == TeamMemberRole.owner ||
        managerIds.contains(member.accountId);
  }

  String _letterFor(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return '#';
    final short = PinyinHelper.getShortPinyin(trimmed).toUpperCase();
    if (short.isEmpty) return '#';
    final first = short[0];
    return RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
  }

  void _toggle(TeamMember member) {
    if (_selected.contains(member.accountId)) {
      setState(() => _selected.remove(member.accountId));
      return;
    }
    if (_selected.length >= widget.maxSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(ContactKitLocalizations.of(context)!.maxSelectionReached),
        ),
      );
      return;
    }
    setState(() => _selected.add(member.accountId));
  }

  void _submit() {
    if (_selected.isEmpty) return;
    final management =
        ref.read(teamManagementSnapshotProvider(widget.teamId)).valueOrNull;
    final managerIds =
        management?.managerAccountIds.toSet() ?? const <String>{};
    final members = ref
            .read(teamMemberSnapshotProvider(widget.teamId))
            .valueOrNull
            ?.members ??
        const <TeamMember>[];
    final disabledIds = members
        .where((member) => _isDisabled(member, managerIds))
        .map((member) => member.accountId)
        .toSet();
    final result = _selected
        .where((accountId) => !disabledIds.contains(accountId))
        .toList(growable: false);
    if (result.isEmpty) return;
    if (result.length > widget.maxSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(ContactKitLocalizations.of(context)!.maxSelectionReached),
        ),
      );
      return;
    }
    context.pop(result);
  }
}

class _ManagementNavBar extends StatelessWidget {
  const _ManagementNavBar({
    required this.title,
    required this.backKey,
    this.trailing,
  });

  final String title;
  final Key backKey;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ContactGlassCircleButton(
                key: backKey,
                icon: 'assets/icons/ic_profile_back.svg',
                semanticLabel:
                    MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 84),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ContactTheme.primaryText,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 26 / 17,
                ),
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: trailing ?? const SizedBox(width: 44, height: 44),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddManagerRow extends StatelessWidget {
  const _AddManagerRow({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const ValueKey('team-manager-add'),
      onTap: onTap,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: ContactTheme.searchBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: 24,
                  color: ContactTheme.primaryText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _zh(context, '添加管理员', 'Add Administrator'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 15,
                    height: 22 / 15,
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

class _ManagerRow extends StatelessWidget {
  const _ManagerRow({
    required this.member,
    required this.canRemove,
    required this.onRemove,
  });

  final TeamMember member;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isOwner = member.role == TeamMemberRole.owner;
    return SizedBox(
      key: ValueKey('team-manager-${member.accountId}'),
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            ContactAvatar(
              accountId: member.accountId,
              title: member.title,
              avatarUrl: member.avatarUrl,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                member.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ContactTheme.primaryText,
                  fontSize: 15,
                  height: 22 / 15,
                ),
              ),
            ),
            if (isOwner)
              _MemberRoleBadge(role: member.role)
            else if (canRemove)
              _ManagerRemoveButton(
                accountId: member.accountId,
                onTap: onRemove,
              )
            else
              _MemberRoleBadge(role: member.role),
          ],
        ),
      ),
    );
  }
}

class _ManagerRemoveButton extends StatelessWidget {
  const _ManagerRemoveButton({
    required this.accountId,
    required this.onTap,
  });

  final String accountId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _zh(context, '移除管理员', 'Remove administrator'),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('team-manager-remove-$accountId'),
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              _zh(context, '移除', 'Remove'),
              style: TextStyle(
                color: ContactTheme.primaryText,
                fontSize: 13,
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RemoveManagerSheet extends StatelessWidget {
  const _RemoveManagerSheet({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = ContactKitLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(top: 20),
          decoration: BoxDecoration(
            color: ContactTheme.cardBackground,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Text(
                  _zh(
                    context,
                    '移除 ${member.title} 的管理员身份？',
                    'Remove ${member.title}\u2019s admin privileges?',
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    height: 26 / 17,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: Column(
                  children: [
                    _RemoveSheetButton(
                      key: const ValueKey('team-manager-remove-confirm'),
                      label: _zh(context, '移除', 'Remove'),
                      color: ContactTheme.destructiveRow,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 16),
                    _RemoveSheetButton(
                      key: const ValueKey('team-manager-remove-cancel'),
                      label: l10n.cancel,
                      color: ContactTheme.primaryText,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerSectionHeader extends StatelessWidget {
  const _PickerSectionHeader({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: ContactTheme.divider)),
        ),
        child: Text(
          letter,
          style: TextStyle(
            color: ContactTheme.rowValue,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            height: 16 / 12,
          ),
        ),
      ),
    );
  }
}

class _MemberPickerRow extends StatelessWidget {
  const _MemberPickerRow({
    required this.member,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final TeamMember member;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('team-picker-member-${member.accountId}'),
      onTap: enabled ? onTap : null,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _PickerSelectionIndicator(selected: selected, enabled: enabled),
              const SizedBox(width: 12),
              Opacity(
                opacity: enabled ? 1 : 0.4,
                child: ContactAvatar(
                  accountId: member.accountId,
                  title: member.title,
                  avatarUrl: member.avatarUrl,
                  size: 40,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 64,
                  alignment: AlignmentDirectional.centerStart,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: ContactTheme.divider),
                    ),
                  ),
                  child: Opacity(
                    opacity: enabled ? 1 : 0.4,
                    child: Text(
                      member.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ContactTheme.primaryText,
                        fontSize: 15,
                        height: 22 / 15,
                      ),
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

class _PickerSelectionIndicator extends StatelessWidget {
  const _PickerSelectionIndicator({
    required this.selected,
    required this.enabled,
  });

  final bool selected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = selected && enabled;
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? UIKitPalette.brand : Colors.transparent,
        border: active
            ? null
            : Border.all(
                color: enabled
                    ? ContactTheme.checkboxBorder
                    : ContactTheme.checkboxDisabledBorder,
                width: 1,
              ),
      ),
      child: active
          ? Icon(
              Icons.check,
              size: 14,
              color: ContactTheme.brandForeground,
            )
          : null,
    );
  }
}

class _MembersNavBar extends StatelessWidget {
  const _MembersNavBar({required this.title, required this.onAdd});

  final String title;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            ContactGlassCircleButton(
              key: const ValueKey('team-members-back'),
              icon: 'assets/icons/ic_profile_back.svg',
              semanticLabel:
                  MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Center(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 26 / 17,
                  ),
                ),
              ),
            ),
            ContactGlassCircleButton(
              key: const ValueKey('team-members-add'),
              icon: 'assets/icons/ic_members_add.svg',
              semanticLabel: _zh(context, '添加成员', 'Add members'),
              onPressed: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}

class _MembersSearchField extends StatelessWidget {
  const _MembersSearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final hintColor = ContactTheme.searchPlaceholder;
    return SizedBox(
      height: 60,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Center(
          child: SizedBox(
            height: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ContactTheme.searchBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 15),
                  SvgPicture.asset(
                    'assets/icons/ic_contacts_search.svg',
                    package: 'contact_kit',
                    width: 24,
                    height: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onChanged: onChanged,
                      textInputAction: TextInputAction.search,
                      textAlignVertical: TextAlignVertical.center,
                      style: TextStyle(
                        color: ContactTheme.primaryText,
                        fontSize: 15,
                        height: 1.5,
                      ),
                      decoration: InputDecoration(
                        hintText: hintText,
                        hintStyle: TextStyle(
                          color: hintColor,
                          fontSize: 15,
                          height: 1.5,
                        ),
                        border: InputBorder.none,
                        isCollapsed: true,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeableMemberRow extends StatefulWidget {
  const _SwipeableMemberRow({
    super.key,
    required this.member,
    required this.canRemove,
    required this.onTap,
    required this.onRemove,
  });

  final TeamMember member;
  final bool canRemove;
  final VoidCallback onTap;
  final Future<void> Function() onRemove;

  @override
  State<_SwipeableMemberRow> createState() => _SwipeableMemberRowState();
}

class _SwipeableMemberRowState extends State<_SwipeableMemberRow> {
  static const double _revealWidth = 56;

  double _offset = 0;
  bool _dragging = false;

  @override
  void didUpdateWidget(covariant _SwipeableMemberRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.canRemove && _offset != 0) {
      _offset = 0;
    }
  }

  void _onDragStart(DragStartDetails details) {
    setState(() => _dragging = true);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!widget.canRemove) return;
    setState(() {
      _offset =
          (_offset + (details.primaryDelta ?? 0)).clamp(-_revealWidth, 0.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (!widget.canRemove) return;
    setState(() {
      _dragging = false;
      _offset = _offset <= -_revealWidth / 2 ? -_revealWidth : 0;
    });
  }

  void _onDragCancel() {
    setState(() {
      _dragging = false;
      _offset = 0;
    });
  }

  Future<void> _remove() async {
    await widget.onRemove();
    if (mounted) setState(() => _offset = 0);
  }

  @override
  Widget build(BuildContext context) {
    final open = _offset < 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: _onDragStart,
      onHorizontalDragUpdate: _onDragUpdate,
      onHorizontalDragEnd: _onDragEnd,
      onHorizontalDragCancel: _onDragCancel,
      child: Stack(
        children: [
          if (widget.canRemove)
            Positioned.fill(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: _MemberDeleteButton(
                    accountId: widget.member.accountId,
                    onTap: _remove,
                  ),
                ),
              ),
            ),
          AnimatedContainer(
            duration:
                _dragging ? Duration.zero : const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(_offset, 0, 0),
            decoration: BoxDecoration(
              color: open
                  ? ContactTheme.searchBackground
                  : ContactTheme.pageBackground,
              borderRadius: BorderRadius.circular(open ? 20 : 0),
            ),
            child: _MemberRowContent(
              member: widget.member,
              onTap: () {
                if (open) {
                  setState(() => _offset = 0);
                } else {
                  widget.onTap();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberRowContent extends StatelessWidget {
  const _MemberRowContent({required this.member, required this.onTap});

  final TeamMember member;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              ContactAvatar(
                accountId: member.accountId,
                title: member.title,
                avatarUrl: member.avatarUrl,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        member.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ContactTheme.primaryText,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                    ),
                    if (member.role != TeamMemberRole.member) ...[
                      const SizedBox(width: 8),
                      _MemberRoleBadge(role: member.role),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberRoleBadge extends StatelessWidget {
  const _MemberRoleBadge({required this.role});

  final TeamMemberRole role;

  @override
  Widget build(BuildContext context) {
    final isOwner = role == TeamMemberRole.owner;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ContactTheme.divider),
      ),
      child: Text(
        isOwner
            ? ContactKitLocalizations.of(context)!.ownerLabel
            : _zh(context, '管理员', 'Admin'),
        style: TextStyle(
          color: isOwner ? ContactTheme.brand : ContactTheme.primaryText,
          fontSize: 13,
          height: 1.2,
        ),
      ),
    );
  }
}

class _MemberDeleteButton extends StatelessWidget {
  const _MemberDeleteButton({
    required this.accountId,
    required this.onTap,
  });

  final String accountId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: _zh(context, '移除成员', 'Remove member'),
      child: Material(
        key: ValueKey('team-member-delete-$accountId'),
        color: ContactTheme.destructiveRow,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/ic_members_delete.svg',
                package: 'contact_kit',
                width: 19,
                height: 19,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RemoveMemberSheet extends StatelessWidget {
  const _RemoveMemberSheet({required this.member});

  final TeamMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = ContactKitLocalizations.of(context)!;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.only(top: 20),
          decoration: BoxDecoration(
            color: ContactTheme.cardBackground,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                child: Text(
                  _zh(
                    context,
                    '移除 ${member.title}',
                    'Remove ${member.title}',
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    height: 26 / 17,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                child: Column(
                  children: [
                    _RemoveSheetButton(
                      key: const ValueKey('team-member-remove-confirm'),
                      label: _zh(context, '移除', 'Remove'),
                      color: ContactTheme.destructiveRow,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 16),
                    _RemoveSheetButton(
                      key: const ValueKey('team-member-remove-cancel'),
                      label: l10n.cancel,
                      color: ContactTheme.primaryText,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RemoveSheetButton extends StatelessWidget {
  const _RemoveSheetButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: Material(
        color: ContactTheme.searchBackground,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w500,
                height: 26 / 17,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScopeRow extends StatelessWidget {
  const _ScopeRow({
    required this.title,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: Text(value),
      trailing: Icon(
        enabled ? Icons.chevron_right : Icons.lock_outline,
        color: ContactTheme.secondaryText,
      ),
      onTap: enabled
          ? onTap
          : () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(_zh(context, '暂无操作权限', 'No permission'))),
              ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1)
            Divider(height: 1, color: ContactTheme.divider),
        ]
      ]),
    );
  }
}

class _UnsupportedTeamState extends StatelessWidget {
  const _UnsupportedTeamState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _zh(context, '讨论组暂不支持群管理功能',
              'Group management is not available for discussion groups'),
          textAlign: TextAlign.center,
          style: TextStyle(color: ContactTheme.secondaryText),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
        child:
            Text(message, style: TextStyle(color: ContactTheme.secondaryText)),
      );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.retry});

  final String message;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 12),
            FilledButton(
                onPressed: retry,
                child: Text(ContactKitLocalizations.of(context)!.retry)),
          ],
        ),
      );
}

String _joinModeLabel(BuildContext context, TeamJoinMode mode) =>
    switch (mode) {
      TeamJoinMode.free => _zh(context, '无需验证', 'No verification'),
      TeamJoinMode.approval => _zh(context, '需要审批', 'Approval required'),
      TeamJoinMode.forbidden => _zh(context, '仅可邀请加入', 'Invite only'),
      TeamJoinMode.unknown => _zh(context, '未知', 'Unknown'),
    };

String _zh(BuildContext context, String zh, String en) {
  return Localizations.localeOf(context).languageCode == 'zh' ? zh : en;
}
