// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'chatkit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ChatKitLocalizationsEn extends ChatKitLocalizations {
  ChatKitLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get chat => 'Chat';

  @override
  String get noConversationSelected => 'No conversation selected';

  @override
  String get conversationId => 'Conversation ID';

  @override
  String get conversationType => 'Conversation type';

  @override
  String get noMessages => 'No messages yet';

  @override
  String get pinnedMessages => 'Mark';

  @override
  String get noPinnedMessages => 'No marked messages';

  @override
  String get favorites => 'Favorites';

  @override
  String get noFavorites => 'No favorites';

  @override
  String get searchMessages => 'Search messages';

  @override
  String get searchHint => 'Search';

  @override
  String get noSearchResults => 'No results';

  @override
  String get forwardedMessages => 'Forwarded messages';

  @override
  String get video => 'Video';

  @override
  String get noImage => 'No image';

  @override
  String get failedToLoadVideo => 'Failed to load video';

  @override
  String get voiceCall => 'Voice call';

  @override
  String get videoCall => 'Video call';

  @override
  String get photo => 'Album';

  @override
  String get imageMessage => 'Image';

  @override
  String get camera => 'Camera';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get recordVideo => 'Record Video';

  @override
  String get file => 'File';

  @override
  String get stickers => 'Stickers';

  @override
  String get select => 'Select';

  @override
  String get copy => 'Copy';

  @override
  String get reply => 'Reply';

  @override
  String get recall => 'Recall';

  @override
  String get delete => 'Delete';

  @override
  String get pin => 'Mark';

  @override
  String get unpin => 'Unmark';

  @override
  String get favorite => 'Favorite';

  @override
  String get translate => 'Translate';

  @override
  String get hideTranslation => 'Hide translation';

  @override
  String get voiceToText => 'Voice to text';

  @override
  String get react => 'React';

  @override
  String get forwardOneByOne => 'Forward one by one';

  @override
  String get mergeForward => 'Merge and forward';

  @override
  String get forward => 'Forward';

  @override
  String get typing => 'typing...';

  @override
  String get read => 'Read';

  @override
  String get unread => 'Unread';

  @override
  String get messageReadStatus => 'Message Read Status';

  @override
  String readCount(int count) {
    return 'Read ($count)';
  }

  @override
  String unreadCount(int count) {
    return 'Unread ($count)';
  }

  @override
  String get allRead => 'All read';

  @override
  String get allUnread => 'All unread';

  @override
  String groupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String messageCount(int count) {
    return '$count messages';
  }

  @override
  String get chatHistory => 'Chat history';

  @override
  String get messageRecalled => 'Message recalled';

  @override
  String get messageUnavailable => 'Message recalled or deleted';

  @override
  String get messageHint => 'Message';

  @override
  String get loadFailed => 'Load failed';

  @override
  String get send => 'Send';

  @override
  String selectedCount(int count) {
    return 'Selected $count';
  }

  @override
  String forwardSelectionLimit(int count) {
    return 'Select no more than $count messages';
  }

  @override
  String get cannotForwardMessages =>
      'Some selected messages cannot be forwarded';

  @override
  String confirmDeleteMessages(int count) {
    return 'Delete $count selected messages?';
  }

  @override
  String get locateMessage => 'Locate message';

  @override
  String get copySuccess => 'Copied';

  @override
  String get forwardTranslation => 'Forward translation';

  @override
  String get chatSettings => 'Chat settings';

  @override
  String get mark => 'Mark';

  @override
  String get messageReminder => 'Notifications';

  @override
  String get pinChat => 'Pin chat';

  @override
  String get blockList => 'Block';

  @override
  String get inviteMembers => 'Invite';

  @override
  String get settingsLoadFailed => 'Could not load settings';

  @override
  String get voiceTooShort => 'Hold for at least one second';

  @override
  String get voiceMaxReached => 'Up to one minute';

  @override
  String get more => 'More';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get locationMessage => 'Location';

  @override
  String get otherMessage => 'Message';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get stickerMessage => 'Sticker';

  @override
  String get callMessage => 'Call';

  @override
  String get me => 'You';

  @override
  String get mentionAll => 'All Member';

  @override
  String get groupMembersTitle => 'Members';

  @override
  String groupMemberCount(int count) {
    return '$count Members';
  }

  @override
  String get history => 'History';

  @override
  String get notifications => 'Notifications';

  @override
  String get myNicknameInGroup => 'My nickname in the group';

  @override
  String get groupMute => 'Group mute';

  @override
  String get inviteOthers => 'Invite others';

  @override
  String get editGroupInfo => 'Edit group info';

  @override
  String get requireInviteeConsent => 'Require invitee\'s consent?';

  @override
  String get everyone => 'Everyone';

  @override
  String get admins => 'Admins';

  @override
  String get administrator => 'Administrator';

  @override
  String get leaveGroup => 'Leave Group';

  @override
  String get leaveDiscussionGroup => 'Leave Discussion Group';

  @override
  String get disbandGroup => 'Disband Group';

  @override
  String get groupProfileTitle => 'Group Info';

  @override
  String get groupAvatar => 'Group Avatar';

  @override
  String get avatar => 'Avatar';

  @override
  String get changeAvatar => 'Change Avatar';

  @override
  String get shoot => 'Shoot';

  @override
  String get album => 'Album';

  @override
  String get defaultAvatar => 'Default Avatar';

  @override
  String get groupName => 'Group Name';

  @override
  String get editName => 'Edit Name';

  @override
  String get editDescription => 'Edit Description';

  @override
  String get discussionGroupName => 'Discussion Group Name';

  @override
  String get groupIntroduction => 'Group Introduction';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String get groupId => 'Group ID';

  @override
  String get groupType => 'Group type';

  @override
  String get advancedGroup => 'Advanced group';

  @override
  String get discussionGroup => 'Discussion group';

  @override
  String get uploadFromAlbum => 'Upload from album';

  @override
  String get presetAvatarHint => 'Or pick a preset avatar';

  @override
  String get operationFailed => 'Operation failed';

  @override
  String get groupIdCopied => 'Group ID copied';

  @override
  String get add => 'Add';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get settingTitle => 'Setting';

  @override
  String get mySettingTitle => 'My Setting';

  @override
  String get permissionTitle => 'Permission';

  @override
  String get groupDismissed => 'This group has been disbanded';

  @override
  String get groupRemoved => 'You have been removed from this group';

  @override
  String get mediaTitle => 'Media';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get noMedia => 'No media yet';

  @override
  String get noDocuments => 'No documents yet';

  @override
  String get retry => 'Retry';

  @override
  String get pinned => 'Marked';

  @override
  String pinnedBy(String name) {
    return '$name Marked';
  }

  @override
  String get messagesTab => 'Messages';

  @override
  String get documentsTab => 'Documents';

  @override
  String get photosVideosTab => 'Photos/Videos';

  @override
  String get searchMessagesPrompt => 'Search Messages';

  @override
  String get saveSuccess => 'Saved';

  @override
  String get saveFailed => 'Save failed';

  @override
  String get chatMutedHint => 'Mute';

  @override
  String get chatNotificationUnknown => 'Unknown notification';

  @override
  String get chatNotificationSeparator => ', ';

  @override
  String chatNotificationTeamInvite(String user, String members) {
    return '$user invited $members to join the group';
  }

  @override
  String chatNotificationDiscussionInvite(String user, String members) {
    return '$user invited $members to join the discussion group';
  }

  @override
  String chatNotificationTeamRemove(String members) {
    return '$members have been removed from the group';
  }

  @override
  String chatNotificationDiscussionRemove(String members) {
    return '$members have been removed from the discussion group';
  }

  @override
  String chatNotificationTeamLeave(String user) {
    return '$user left the group';
  }

  @override
  String chatNotificationDiscussionLeave(String user) {
    return '$user left the discussion group';
  }

  @override
  String chatNotificationTeamDismiss(String user) {
    return '$user disbanded the group';
  }

  @override
  String chatNotificationJoinApproved(String members) {
    return 'Manager approved $members\'s request to join';
  }

  @override
  String chatNotificationOwnerTransferred(String user, String members) {
    return '$user transferred group ownership to $members';
  }

  @override
  String chatNotificationManagerAdded(String member) {
    return '$member was set as manager';
  }

  @override
  String chatNotificationManagerRemoved(String member) {
    return '$member was removed as manager';
  }

  @override
  String chatNotificationInviteAccepted(String user, String members) {
    return '$user accepted $members\'s invitation to join';
  }

  @override
  String chatNotificationMuted(String members) {
    return '$members was muted by the manager';
  }

  @override
  String chatNotificationUnmuted(String members) {
    return '$members was unmuted by the manager';
  }

  @override
  String chatNotificationNameUpdated(String user, String name) {
    return '$user updated the group name to \"$name\"';
  }

  @override
  String chatNotificationIntroUpdated(String user) {
    return '$user updated the group description';
  }

  @override
  String chatNotificationAnnouncementUpdated(String notice) {
    return 'Group announcement changed to $notice';
  }

  @override
  String chatNotificationJoinModeApply(String user) {
    return '$user enabled join approval';
  }

  @override
  String chatNotificationJoinModeFree(String user) {
    return '$user disabled join approval';
  }

  @override
  String get chatNotificationJoinModeInviteOnly =>
      'Group join permission changed: nobody can apply to join';

  @override
  String chatNotificationExtensionUpdated(String value) {
    return 'Group extension updated to $value';
  }

  @override
  String chatNotificationAvatarUpdated(String user) {
    return '$user updated the group avatar';
  }

  @override
  String chatNotificationInviteScopeUpdated(String user, String permission) {
    return '$user updated the invite permission to \"$permission\"';
  }

  @override
  String chatNotificationInfoScopeUpdated(String user, String permission) {
    return '$user updated the group info permission to \"$permission\"';
  }

  @override
  String chatNotificationInviteeApprovalOn(String user) {
    return '$user enabled approval for group invitations';
  }

  @override
  String chatNotificationInviteeApprovalOff(String user) {
    return '$user disabled approval for group invitations';
  }

  @override
  String chatNotificationExtensionScopeUpdated(String permission) {
    return 'Group extension edit permission changed to $permission';
  }

  @override
  String get chatNotificationMuteAll => 'Group mute enabled';

  @override
  String get chatNotificationUnmuteAll => 'Group mute disabled';

  @override
  String get chatNotificationAitAllEveryone =>
      '@all permission updated to everyone';

  @override
  String get chatNotificationAitAllManagers =>
      '@all permission updated to owner and admins';
}
