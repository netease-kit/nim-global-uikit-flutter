// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_profile_controller.dart';
import 'contact_theme.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/profile_background.dart';

/// The friend profile page.
///
/// The layout follows Figma node `24053-17860`: a glass navigation bar, an
/// 80pt avatar carrying the peer presence dot, the name, phone and signature,
/// white quick action tiles on a gray content panel, the Basic Information and
/// More action cards, and the centered destructive `Block` card.
class FriendProfilePage extends ConsumerWidget {
  const FriendProfilePage({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ContactKitLocalizations.of(context)!;
    final asyncProfile = ref.watch(friendProfileProvider(accountId));
    final myAccountId = ref.watch(currentAccountIdProvider);
    final isSelf = myAccountId != null && myAccountId == accountId;
    final presence = ref.watch(accountOnlineProvider(accountId)).valueOrNull;
    final profile = asyncProfile.valueOrNull;
    final isAddFriendPage = profile != null && !isSelf && !profile.isFriend;
    return Scaffold(
      backgroundColor: isAddFriendPage
          ? ContactTheme.panelBackground
          : ContactTheme.pageBackground,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (ContactTheme.showProfileHeroBackground)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ContactProfileBackground(
                imageKey: ValueKey('friend-profile-background-image'),
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                _ProfileNavBar(
                  title: localizations.contacts,
                  onBack: () => _goBack(context),
                  actions: profile != null && !isSelf
                      ? _ProfileMenuButton(
                          profile: profile,
                          onSelected: (action) => _onMenuAction(
                            context,
                            ref,
                            profile,
                            action,
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: asyncProfile.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) =>
                        _ErrorState(onRetry: () => _retry(ref)),
                    data: (profile) {
                      if (!isSelf && !profile.isFriend) {
                        return _AddFriendBody(
                          profile: profile,
                          online: presence ?? profile.online,
                          onAddFriend: () => _addFriend(context, ref, profile),
                        );
                      }
                      return _ProfileBody(
                        profile: profile,
                        isSelf: isSelf,
                        online: presence ?? profile.online,
                        actions: _actionsFor(context, ref, profile, isSelf),
                      );
                    },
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
    }
  }

  void _retry(WidgetRef ref) {
    ref.invalidate(friendProfileProvider(accountId));
    ref.invalidate(accountOnlineProvider(accountId));
  }

  _ProfileActions _actionsFor(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
    bool isSelf,
  ) {
    if (isSelf || !profile.isFriend) {
      return const _ProfileActions();
    }
    final capability = ref.watch(chatCallCapabilityProvider);
    final canCall = profile.isFriend && (capability?.isAvailable ?? false);
    return _ProfileActions(
      onMessage: () => _openChat(context, ref, profile),
      onVideoCall:
          canCall ? () => _startCall(context, ref, profile, video: true) : null,
      onAudioCall: canCall
          ? () => _startCall(context, ref, profile, video: false)
          : null,
      onSearch: profile.isFriend
          ? () => _openChatSearch(context, ref, profile)
          : null,
      onAddFriend:
          profile.isFriend ? null : () => _addFriend(context, ref, profile),
      onRemark:
          profile.isFriend ? () => _editRemark(context, ref, profile) : null,
      onBlock: () => _toggleBlock(context, ref, profile),
      onMedia: profile.isFriend
          ? () => _openChatSearch(
                context,
                ref,
                profile,
                tab: ChatSearchTabs.media,
              )
          : null,
      onDocuments: profile.isFriend
          ? () => _openChatSearch(
                context,
                ref,
                profile,
                tab: ChatSearchTabs.documents,
              )
          : null,
      onPinned:
          profile.isFriend ? () => _openPinned(context, ref, profile) : null,
    );
  }

  Future<String?> _conversationId(WidgetRef ref, String accountId) {
    return ref.read(conversationIdServiceProvider).p2pConversationId(accountId);
  }

  Future<void> _openChat(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
  ) async {
    final conversationId = await _conversationId(ref, profile.accountId);
    if (conversationId == null || !context.mounted) {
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

  Future<void> _openChatSearch(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile, {
    String tab = ChatSearchTabs.messages,
  }) async {
    final conversationId = await _conversationId(ref, profile.accountId);
    if (conversationId == null || !context.mounted) {
      return;
    }
    final messageId = await context.pushNamed<String>(
      UIKitRouteNames.chatSearch,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.tab: tab,
      },
    );
    if (!context.mounted || messageId == null || messageId.isEmpty) {
      return;
    }
    await context.pushNamed(
      UIKitRouteNames.chat,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.conversationType: 'p2p',
        UIKitRouteParams.messageId: messageId,
      },
    );
  }

  Future<void> _openPinned(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
  ) async {
    final conversationId = await _conversationId(ref, profile.accountId);
    if (conversationId == null || !context.mounted) {
      return;
    }
    final messageId = await context.pushNamed<String>(
      UIKitRouteNames.chatPin,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
      },
    );
    if (!context.mounted) {
      return;
    }
    if (messageId == null || messageId.isEmpty) {
      return;
    }
    await context.pushNamed(
      UIKitRouteNames.chat,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.conversationType: 'p2p',
        UIKitRouteParams.messageId: messageId,
      },
    );
  }

  Future<void> _startCall(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile, {
    required bool video,
  }) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final capability = ref.read(chatCallCapabilityProvider);
    if (capability == null || !capability.isAvailable) {
      return;
    }
    final conversationId = await _conversationId(ref, profile.accountId);
    if (conversationId == null) {
      return;
    }
    try {
      if (video) {
        await capability.startVideoCall(conversationId);
      } else {
        await capability.startVoiceCall(conversationId);
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context, localizations);
      }
    }
  }

  Future<void> _addFriend(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
  ) async {
    final localizations = ContactKitLocalizations.of(context)!;
    try {
      if (profile.isBlocked) {
        await ref.read(blacklistRepositoryProvider).unblock(profile.accountId);
      }
      await ref.read(friendRepositoryProvider).addFriend(profile.accountId);
      ref.invalidate(friendProfileProvider(accountId));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(localizations.friendRequestSent)),
          );
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context, localizations);
      }
    }
  }

  Future<void> _onMenuAction(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
    _ProfileMenuAction action,
  ) async {
    switch (action) {
      case _ProfileMenuAction.remark:
        await _editRemark(context, ref, profile);
      case _ProfileMenuAction.delete:
        await _deleteFriend(context, ref, profile);
      case _ProfileMenuAction.block:
        await _toggleBlock(context, ref, profile);
    }
  }

  Future<void> _deleteFriend(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
  ) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final confirmed = await _confirm(
      context,
      title: localizations.deleteFriendConfirmTitle,
      message: localizations.deleteFriendConfirmMessage,
      actionLabel: localizations.delete,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      await ref.read(friendRepositoryProvider).deleteFriend(profile.accountId);
      if (context.mounted) {
        context.pop();
      }
    } catch (_) {
      if (context.mounted) {
        _showError(context, localizations);
      }
    }
  }

  Future<void> _toggleBlock(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
  ) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final confirmed = await _confirmBlock(
      context,
      profile: profile,
      title: profile.isBlocked
          ? localizations.unblockConfirmTitle(profile.title)
          : localizations.blockConfirmTitle(profile.title),
      actionLabel: profile.isBlocked
          ? localizations.unblockUser
          : localizations.blockUser,
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    try {
      final repository = ref.read(blacklistRepositoryProvider);
      if (profile.isBlocked) {
        await repository.unblock(profile.accountId);
      } else {
        await repository.blockUsers([profile.accountId]);
      }
      ref.invalidate(friendProfileProvider(accountId));
    } catch (_) {
      if (context.mounted) {
        _showError(context, localizations);
      }
    }
  }

  Future<void> _editRemark(
    BuildContext context,
    WidgetRef ref,
    FriendProfile profile,
  ) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final controller = TextEditingController(text: profile.alias ?? '');
    final remark = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localizations.editRemark),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: localizations.remarkHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(localizations.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (remark == null || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(friendRepositoryProvider)
          .updateAlias(profile.accountId, remark);
      ref.invalidate(friendProfileProvider(accountId));
    } catch (_) {
      if (context.mounted) {
        _showError(context, localizations);
      }
    }
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String actionLabel,
  }) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: ContactTheme.destructiveRow,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<bool> _confirmBlock(
    BuildContext context, {
    required FriendProfile profile,
    required String title,
    required String actionLabel,
  }) async {
    final localizations = ContactKitLocalizations.of(context)!;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x66000000),
      elevation: 0,
      enableDrag: false,
      builder: (sheetContext) => _BlockConfirmSheet(
        profile: profile,
        title: title,
        actionLabel: actionLabel,
        cancelLabel: localizations.cancel,
      ),
    );
    return confirmed ?? false;
  }

  void _showError(BuildContext context, ContactKitLocalizations localizations) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(localizations.operationFailed)),
      );
  }
}

enum _ProfileMenuAction { remark, delete, block }

/// The actions available on one friend profile.
class _ProfileActions {
  const _ProfileActions({
    this.onMessage,
    this.onVideoCall,
    this.onAudioCall,
    this.onSearch,
    this.onAddFriend,
    this.onRemark,
    this.onBlock,
    this.onMedia,
    this.onDocuments,
    this.onPinned,
  });

  final VoidCallback? onMessage;
  final VoidCallback? onVideoCall;
  final VoidCallback? onAudioCall;
  final VoidCallback? onSearch;
  final VoidCallback? onAddFriend;
  final VoidCallback? onRemark;
  final VoidCallback? onBlock;
  final VoidCallback? onMedia;
  final VoidCallback? onDocuments;
  final VoidCallback? onPinned;

  bool get hasAny =>
      onMessage != null ||
      onVideoCall != null ||
      onAudioCall != null ||
      onSearch != null ||
      onAddFriend != null;
}

/// The glass top bar of the friend profile page.
class _ProfileNavBar extends StatelessWidget {
  const _ProfileNavBar({
    required this.title,
    required this.onBack,
    this.actions,
  });

  final String title;
  final VoidCallback onBack;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: title,
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 0),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: MaterialLocalizations.of(context).backButtonTooltip,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBack,
                  child: const _GlassCircleButton(
                    icon: 'assets/icons/ic_profile_back.svg',
                  ),
                ),
              ),
              const Spacer(),
              if (actions != null) actions!,
            ],
          ),
        ),
      ),
    );
  }
}

/// A 44pt circular glass button matching the Figma navigation controls.
class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({required this.icon});

  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: ContactTheme.glassButtonBackground,
        border: Border.all(color: ContactTheme.glassButtonBorder, width: 0.55),
        boxShadow: const [
          BoxShadow(
            color: Color(0x05000000),
            offset: Offset(0, 8.8),
            blurRadius: 16.5,
          ),
        ],
      ),
      child: Center(
        child: SvgPicture.asset(
          icon,
          package: 'contact_kit',
          width: 24,
          height: 24,
          colorFilter: ColorFilter.mode(
            ContactTheme.primaryText,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

/// The overflow menu of the friend profile page.
class _ProfileMenuButton extends StatelessWidget {
  const _ProfileMenuButton({
    required this.profile,
    required this.onSelected,
  });

  final FriendProfile profile;
  final ValueChanged<_ProfileMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return PopupMenuButton<_ProfileMenuAction>(
      tooltip: MaterialLocalizations.of(context).showMenuTooltip,
      onSelected: onSelected,
      itemBuilder: (context) => profile.isFriend
          ? [
              PopupMenuItem(
                value: _ProfileMenuAction.remark,
                child: Text(localizations.editRemark),
              ),
              PopupMenuItem(
                value: _ProfileMenuAction.delete,
                child: Text(
                  localizations.removeFriend,
                  style: TextStyle(color: ContactTheme.destructiveRow),
                ),
              ),
            ]
          : [
              PopupMenuItem(
                value: _ProfileMenuAction.block,
                child: Text(
                  profile.isBlocked
                      ? localizations.unblockUser
                      : localizations.blockUser,
                  style: TextStyle(color: ContactTheme.destructiveRow),
                ),
              ),
            ],
      child: const _GlassCircleButton(
        icon: 'assets/icons/ic_profile_more.svg',
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.profile,
    required this.isSelf,
    required this.online,
    required this.actions,
  });

  final FriendProfile profile;
  final bool isSelf;
  final bool online;
  final _ProfileActions actions;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final showMore = !isSelf && profile.isFriend;
    final basicRows = <Widget>[
      _ProfileRow(
        label: localizations.birthdayLabel,
        value: profile.birthday ?? '',
      ),
      _ProfileRow(
        label: localizations.mobileLabel,
        value: profile.mobile ?? '',
      ),
      _ProfileRow(
        label: localizations.emailLabel,
        value: profile.email ?? '',
      ),
    ];
    final moreRows = <Widget>[
      if (showMore && actions.onMedia != null)
        _ProfileRow(
          label: localizations.mediaLabel,
          value: '',
          onTap: actions.onMedia,
          showChevron: true,
        ),
      if (showMore && actions.onDocuments != null)
        _ProfileRow(
          label: localizations.documentsLabel,
          value: '',
          onTap: actions.onDocuments,
          showChevron: true,
        ),
      if (showMore && actions.onPinned != null)
        _ProfileRow(
          label: localizations.pinnedMessageLabel,
          value: '',
          onTap: actions.onPinned,
          showChevron: true,
        ),
    ];
    final hasBlock = !isSelf;
    final hasPanel = basicRows.isNotEmpty || moreRows.isNotEmpty || hasBlock;
    final signature = profile.signature;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProfileHeader(
                  profile: profile,
                  online: online,
                  showOnline: !isSelf,
                ),
                if (signature != null && signature.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      signature,
                      maxLines: 1,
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
        if (actions.hasAny)
          SliverToBoxAdapter(
            child: _QuickActionsRow(actions: actions),
          ),
        if (hasPanel)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 20),
              child: ColoredBox(
                color: ContactTheme.panelBackground,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (basicRows.isNotEmpty)
                        _ProfileCard(
                          title: localizations.basicInformation,
                          children: basicRows,
                        ),
                      if (basicRows.isNotEmpty && moreRows.isNotEmpty)
                        const SizedBox(height: 12),
                      if (moreRows.isNotEmpty)
                        _ProfileCard(
                          title: localizations.moreAction,
                          children: moreRows,
                        ),
                      if ((basicRows.isNotEmpty || moreRows.isNotEmpty) &&
                          hasBlock)
                        const SizedBox(height: 12),
                      if (hasBlock)
                        _BlockRowCard(
                          label:
                              '${profile.isBlocked ? localizations.unblockUser : localizations.blockUser} ${profile.title}',
                          onTap: actions.onBlock,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }
}

/// The non-friend page reached from the people search result.
///
/// It follows Figma node `24119-12888`: the shared profile header and
/// signature on a light background, an empty gray content area, and the
/// bottom `Add Friend` primary button.
class _AddFriendBody extends StatelessWidget {
  const _AddFriendBody({
    required this.profile,
    required this.online,
    required this.onAddFriend,
  });

  final FriendProfile profile;
  final bool online;
  final VoidCallback onAddFriend;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final signature = profile.signature;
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
                      _ProfileHeader(
                        profile: profile,
                        online: online,
                        showOnline: true,
                      ),
                      if (signature != null && signature.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            signature,
                            maxLines: 2,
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
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 40),
          child: SizedBox(
            height: 40,
            child: FilledButton(
              key: const ValueKey('profile-add-friend-button'),
              onPressed: onAddFriend,
              style: FilledButton.styleFrom(
                backgroundColor: UIKitPalette.brand,
                foregroundColor: ContactTheme.brandForeground,
                padding: EdgeInsets.zero,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              child: Text(localizations.addFriend),
            ),
          ),
        ),
      ],
    );
  }
}

/// Figma profile header: 80pt avatar, name and phone number.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.online,
    required this.showOnline,
  });

  final FriendProfile profile;
  final bool online;
  final bool showOnline;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: Row(
        children: [
          ContactAvatar(
            accountId: profile.accountId,
            title: profile.title,
            avatarUrl: profile.avatarUrl,
            size: 80,
            showOnline: showOnline,
            online: online,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.title,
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
                  profile.mobile ?? profile.accountId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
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

/// One tile of the quick action row.
class _QuickAction {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;
}

/// Figma quick actions: equal width, 66pt tall tiles with a 24pt icon.
class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({required this.actions});

  final _ProfileActions actions;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final tiles = <_QuickAction>[
      if (actions.onMessage != null)
        _QuickAction(
          icon: 'assets/icons/ic_profile_message.svg',
          label: localizations.sendMessage,
          onTap: actions.onMessage!,
        ),
      if (actions.onVideoCall != null)
        _QuickAction(
          icon: 'assets/icons/ic_profile_video.svg',
          label: localizations.profileVideoAction,
          onTap: actions.onVideoCall!,
        ),
      if (actions.onAudioCall != null)
        _QuickAction(
          icon: 'assets/icons/ic_profile_audio.svg',
          label: localizations.profileAudioAction,
          onTap: actions.onAudioCall!,
        ),
      if (actions.onSearch != null)
        _QuickAction(
          icon: 'assets/icons/ic_profile_search.svg',
          label: localizations.searchButton,
          onTap: actions.onSearch!,
        ),
      if (actions.onAddFriend != null)
        _QuickAction(
          icon: 'assets/icons/ic_contacts_add.svg',
          label: localizations.addFriend,
          onTap: actions.onAddFriend!,
        ),
    ];
    if (tiles.isEmpty) {
      return const SizedBox.shrink();
    }
    return ColoredBox(
      color: ContactTheme.panelBackground,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            for (var index = 0; index < tiles.length; index++) ...[
              if (index > 0) const SizedBox(width: 12),
              Expanded(child: _QuickActionTile(action: tiles[index])),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ContactTheme.actionTileBackground,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                action.icon,
                package: 'contact_kit',
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  ContactTheme.actionTileIcon,
                  BlendMode.srcIn,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ContactTheme.actionTileForeground,
                  fontSize: 12,
                  height: 16 / 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A white rounded card with a 17pt title and a hairline below the title.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ContactTheme.cardBackground,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: ContactTheme.divider),
                ),
              ),
              child: Text(
                title,
                style: TextStyle(
                  color: ContactTheme.sectionTitle,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// One `label / value` row inside a profile card.
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.label,
    required this.value,
    this.onTap,
    this.showChevron = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final row = SizedBox(
      height: 56,
      child: Row(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ContactTheme.primaryText,
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: ContactTheme.profileValueText,
                fontSize: 15,
                height: 20 / 15,
                letterSpacing: -0.23,
              ),
            ),
          ),
          if (showChevron) ...[
            const SizedBox(width: 12),
            const _ProfileChevron(),
          ],
        ],
      ),
    );
    if (onTap == null) {
      return row;
    }
    return InkWell(onTap: onTap, child: row);
  }
}

/// The centered red destructive row in its own rounded card.
class _BlockRowCard extends StatelessWidget {
  const _BlockRowCard({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ContactTheme.cardBackground,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ContactTheme.destructiveRow,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 6x12 chevron used by profile rows.
class _ProfileChevron extends StatelessWidget {
  const _ProfileChevron();

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/ic_profile_chevron.svg',
      package: 'contact_kit',
      width: 6,
      height: 12,
      colorFilter: ColorFilter.mode(
        ContactTheme.profileChevron,
        BlendMode.srcIn,
      ),
    );
  }
}

/// Figma `24053-19911` block/unblock confirmation bottom sheet.
class _BlockConfirmSheet extends StatelessWidget {
  const _BlockConfirmSheet({
    required this.profile,
    required this.title,
    required this.actionLabel,
    required this.cancelLabel,
  });

  final FriendProfile profile;
  final String title;
  final String actionLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ContactTheme.cardBackground,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  ContactAvatar(
                    accountId: profile.accountId,
                    title: profile.title,
                    avatarUrl: profile.avatarUrl,
                    size: 80,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ContactTheme.primaryText,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              left: false,
              right: false,
              minimum: const EdgeInsets.only(bottom: 40),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _SheetActionButton(
                      label: actionLabel,
                      foregroundColor: ContactTheme.destructiveRow,
                      onTap: () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(height: 16),
                    _SheetActionButton(
                      label: cancelLabel,
                      foregroundColor: ContactTheme.primaryText,
                      onTap: () => Navigator.of(context).pop(false),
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

class _SheetActionButton extends StatelessWidget {
  const _SheetActionButton({
    required this.label,
    required this.foregroundColor,
    required this.onTap,
  });

  final String label;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: Material(
        color: ContactTheme.sheetButtonBackground,
        borderRadius: BorderRadius.circular(999),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 17,
                height: 1.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 56, color: ContactTheme.offline),
          const SizedBox(height: 12),
          Text(localizations.loadFailed),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: Text(localizations.retry)),
        ],
      ),
    );
  }
}
