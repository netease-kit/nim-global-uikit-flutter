// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'chatkit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class ChatKitLocalizationsJa extends ChatKitLocalizations {
  ChatKitLocalizationsJa([String locale = 'ja']) : super(locale);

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
  String get takePhoto => '写真を撮る';

  @override
  String get recordVideo => '動画を撮る';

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
  String get messageReadStatus => 'メッセージの既読状態';

  @override
  String readCount(int count) {
    return '既読 ($count)';
  }

  @override
  String unreadCount(int count) {
    return '未読 ($count)';
  }

  @override
  String get allRead => 'すべて既読';

  @override
  String get allUnread => 'すべて未読';

  @override
  String groupMembers(int count) {
    return '$count 人のメンバー';
  }

  @override
  String messageCount(int count) {
    return '$count件のメッセージ';
  }

  @override
  String get chatHistory => 'チャット履歴';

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
    return '$count selected';
  }

  @override
  String forwardSelectionLimit(int count) {
    return 'メッセージは$count件まで選択できます';
  }

  @override
  String get cannotForwardMessages => '転送できないメッセージが選択されています';

  @override
  String confirmDeleteMessages(int count) {
    return '選択した$count件のメッセージを削除しますか？';
  }

  @override
  String get locateMessage => 'メッセージを表示';

  @override
  String get copySuccess => 'コピーしました';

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
  String get mentionAll => '全員';

  @override
  String get groupMembersTitle => 'メンバー';

  @override
  String groupMemberCount(int count) {
    return '$count 人のメンバー';
  }

  @override
  String get history => 'チャット履歴';

  @override
  String get notifications => '通知';

  @override
  String get myNicknameInGroup => 'グループ内のニックネーム';

  @override
  String get groupMute => 'グループ全体のミュート';

  @override
  String get inviteOthers => '招待できる人';

  @override
  String get editGroupInfo => 'グループ情報の編集';

  @override
  String get requireInviteeConsent => '招待に同意が必要';

  @override
  String get everyone => '全員';

  @override
  String get admins => '管理者以上';

  @override
  String get administrator => '管理者';

  @override
  String get leaveGroup => 'グループを退出';

  @override
  String get leaveDiscussionGroup => '討論グループを退出';

  @override
  String get disbandGroup => 'グループを解散';

  @override
  String get groupProfileTitle => 'グループ情報';

  @override
  String get groupAvatar => 'グループアイコン';

  @override
  String get avatar => 'アバター';

  @override
  String get changeAvatar => 'アバターを変更';

  @override
  String get shoot => '撮影';

  @override
  String get album => 'アルバム';

  @override
  String get defaultAvatar => 'デフォルトアバター';

  @override
  String get groupName => 'グループ名';

  @override
  String get editName => '名前を編集';

  @override
  String get editDescription => '説明を編集';

  @override
  String get discussionGroupName => '討論グループ名';

  @override
  String get groupIntroduction => 'グループ紹介';

  @override
  String get save => '保存';

  @override
  String get done => '完了';

  @override
  String get groupId => 'グループID';

  @override
  String get groupType => 'グループ種別';

  @override
  String get advancedGroup => '高機能グループ';

  @override
  String get discussionGroup => '討論グループ';

  @override
  String get uploadFromAlbum => 'アルバムから選択';

  @override
  String get presetAvatarHint => 'またはプリセットを選択';

  @override
  String get operationFailed => 'Operation failed';

  @override
  String get groupIdCopied => 'グループIDをコピーしました';

  @override
  String get add => '追加';

  @override
  String get comingSoon => '近日公開';

  @override
  String get confirm => '確認';

  @override
  String get cancel => 'キャンセル';

  @override
  String get settingTitle => '設定';

  @override
  String get mySettingTitle => '自分の設定';

  @override
  String get permissionTitle => '権限';

  @override
  String get groupDismissed => 'このグループは解散されました';

  @override
  String get groupRemoved => 'このグループから削除されました';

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
