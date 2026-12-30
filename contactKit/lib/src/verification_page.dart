// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_config.dart';
import 'contact_theme.dart';
import 'verification_controller.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/glass_controls.dart';

/// The friend and team verification message page.
class VerificationPage extends ConsumerStatefulWidget {
  const VerificationPage({super.key});

  @override
  ConsumerState<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends ConsumerState<VerificationPage> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(contactKitConfigProvider);
    final localizations = ContactKitLocalizations.of(context)!;
    final tabs = <VerificationTab>[
      VerificationTab.friend,
      if (config.enableTeam && config.groupJoinApprovalEnabled)
        VerificationTab.team,
    ];
    final activeTab = tabs[_tabIndex.clamp(0, tabs.length - 1)];
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          ref.read(verificationControllerProvider.notifier).markRead();
        }
      },
      child: DefaultTabController(
        length: tabs.length,
        child: Scaffold(
          backgroundColor: ContactTheme.pageBackground,
          body: SafeArea(
            child: Column(
              children: [
                _NotificationHeader(
                  title: localizations.notificationsTitle,
                  clearLabel: localizations.clearAll,
                  onBack: _goBack,
                  onClear: () => _confirmClear(activeTab),
                ),
                TabBar(
                  onTap: (index) => setState(() => _tabIndex = index),
                  tabs: [
                    for (final tab in tabs)
                      Tab(
                        text: tab == VerificationTab.friend
                            ? localizations.friendVerificationTab
                            : localizations.teamVerificationTab,
                      ),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      for (final tab in tabs) _VerificationList(tab: tab),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _confirmClear(VerificationTab tab) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.clearConfirmTitle),
        content: Text(localizations.clearConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: ContactTheme.unread),
            child: Text(localizations.clear),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(verificationControllerProvider.notifier).clear(tab);
    } catch (_) {
      if (mounted) {
        _showError();
      }
    }
  }

  void _showError() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ContactKitLocalizations.of(context)!.operationFailed,
          ),
        ),
      );
  }
}

/// The 60pt glass navigation header used by the notifications page.
///
/// Mirrors Figma node `24584-15866`: a circular glass back button, a centered
/// 17pt semibold title and a trailing circular glass action. The trailing
/// action keeps the title centered while preserving the clear-all entry.
class _NotificationHeader extends StatelessWidget {
  const _NotificationHeader({
    required this.title,
    required this.clearLabel,
    required this.onBack,
    required this.onClear,
  });

  final String title;
  final String clearLabel;
  final VoidCallback onBack;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 56),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ContactTheme.primaryText,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
          PositionedDirectional(
            start: 12,
            child: ContactGlassCircleButton(
              key: const ValueKey('notifications-back'),
              icon: 'assets/icons/ic_profile_back.svg',
              onPressed: onBack,
              semanticLabel:
                  MaterialLocalizations.of(context).backButtonTooltip,
            ),
          ),
          PositionedDirectional(
            end: 12,
            child: ContactGlassCircleButton(
              key: const ValueKey('notifications-clear'),
              icon: 'assets/icons/ic_members_delete.svg',
              iconSize: 20,
              onPressed: onClear,
              semanticLabel: clearLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationList extends ConsumerWidget {
  const _VerificationList({required this.tab});

  final VerificationTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncState = ref.watch(verificationControllerProvider);
    final localizations = ContactKitLocalizations.of(context)!;
    return asyncState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizations.loadFailed),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () =>
                  ref.read(verificationControllerProvider.notifier).retry(),
              child: Text(localizations.retry),
            ),
          ],
        ),
      ),
      data: (state) {
        final items = state.itemsFor(tab);
        if (items.isEmpty) {
          return Center(
            child: Text(
              localizations.emptyVerifications,
              style: TextStyle(color: ContactTheme.secondaryText),
            ),
          );
        }
        return NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollEndNotification) {
              ref.read(verificationControllerProvider.notifier).loadMore(tab);
            }
            return false;
          },
          child: ListView.separated(
            itemCount: items.length + (state.loadingFor(tab) ? 1 : 0),
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: ContactTheme.divider,
            ),
            itemBuilder: (context, index) {
              if (index >= items.length) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              return _VerificationRow(item: items[index]);
            },
          ),
        );
      },
    );
  }
}

class _VerificationRow extends ConsumerWidget {
  const _VerificationRow({required this.item});

  final VerificationItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ContactKitLocalizations.of(context)!;
    final actionText = switch (item.tab) {
      VerificationTab.friend => localizations.requestAddFriend,
      VerificationTab.team => switch (item.teamAction) {
          TeamVerificationAction.invitation =>
            localizations.requestJoinTeamInvitation,
          TeamVerificationAction.rejectApplication =>
            localizations.teamJoinApplicationRejected,
          TeamVerificationAction.rejectInvitation =>
            localizations.teamJoinInvitationRejected,
          TeamVerificationAction.application => localizations.requestJoinTeam,
          null => localizations.requestJoinTeam,
        },
    };
    return Container(
      color: item.unread
          ? ContactTheme.searchBackground.withValues(alpha: 0.5)
          : ContactTheme.cardBackground,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ContactAvatar(
            accountId: item.targetId,
            title: item.title,
            avatarUrl: item.avatarUrl,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.postscript?.isNotEmpty == true
                      ? '${item.postscript} · $actionText'
                      : actionText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                _Actions(item: item),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends ConsumerWidget {
  const _Actions({required this.item});

  final VerificationItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ContactKitLocalizations.of(context)!;
    final teamAction = item.teamAction;
    if (item.tab == VerificationTab.team &&
        (teamAction == TeamVerificationAction.rejectApplication ||
            teamAction == TeamVerificationAction.rejectInvitation)) {
      return const SizedBox.shrink();
    }
    if (!item.isPending) {
      final text = switch (item.status) {
        VerificationStatus.accepted => localizations.accepted,
        VerificationStatus.rejected => localizations.rejected,
        VerificationStatus.expired => localizations.expired,
        VerificationStatus.pending => '',
      };
      return Text(
        text,
        style: TextStyle(
          color: ContactTheme.secondaryText,
          fontSize: 13,
        ),
      );
    }
    return Row(
      children: [
        SizedBox(
          height: 30,
          child: FilledButton(
            onPressed: () => _accept(context, ref, localizations),
            child: Text(localizations.accept),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 30,
          child: OutlinedButton(
            onPressed: () => _reject(context, ref),
            child: Text(localizations.reject),
          ),
        ),
      ],
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    ContactKitLocalizations localizations,
  ) async {
    try {
      await ref.read(verificationControllerProvider.notifier).accept(
            item,
            greeting: localizations.verificationGreeting,
          );
    } catch (_) {
      if (context.mounted) {
        _showError(context, localizations);
      }
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(verificationControllerProvider.notifier).reject(item);
    } catch (_) {
      if (context.mounted) {
        _showError(context, ContactKitLocalizations.of(context)!);
      }
    }
  }

  void _showError(BuildContext context, ContactKitLocalizations localizations) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(localizations.operationFailed)),
      );
  }
}
