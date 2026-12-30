// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'chatkit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class ChatKitLocalizationsAr extends ChatKitLocalizations {
  ChatKitLocalizationsAr([String locale = 'ar']) : super(locale);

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
  String get takePhoto => 'التقاط صورة';

  @override
  String get recordVideo => 'تسجيل فيديو';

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
  String get messageReadStatus => 'حالة قراءة الرسالة';

  @override
  String readCount(int count) {
    return 'مقروء ($count)';
  }

  @override
  String unreadCount(int count) {
    return 'غير مقروء ($count)';
  }

  @override
  String get allRead => 'الكل مقروء';

  @override
  String get allUnread => 'الكل غير مقروء';

  @override
  String groupMembers(int count) {
    return '$count عضو';
  }

  @override
  String messageCount(int count) {
    return '$count رسالة';
  }

  @override
  String get chatHistory => 'سجل الدردشة';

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
    return 'حدد ما لا يزيد عن $count رسالة';
  }

  @override
  String get cannotForwardMessages => 'لا يمكن إعادة توجيه بعض الرسائل المحددة';

  @override
  String confirmDeleteMessages(int count) {
    return 'حذف الرسائل المحددة ($count)؟';
  }

  @override
  String get locateMessage => 'تحديد موقع الرسالة';

  @override
  String get copySuccess => 'تم النسخ';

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
  String get mentionAll => 'جميع الأعضاء';

  @override
  String get groupMembersTitle => 'الأعضاء';

  @override
  String groupMemberCount(int count) {
    return '$count عضو';
  }

  @override
  String get history => 'السجل';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get myNicknameInGroup => 'اسمي في المجموعة';

  @override
  String get groupMute => 'كتم المجموعة';

  @override
  String get inviteOthers => 'دعوة الآخرين';

  @override
  String get editGroupInfo => 'تعديل معلومات المجموعة';

  @override
  String get requireInviteeConsent => 'طلب موافقة المدعو؟';

  @override
  String get everyone => 'الجميع';

  @override
  String get admins => 'المشرفون';

  @override
  String get administrator => 'مشرف';

  @override
  String get leaveGroup => 'مغادرة المجموعة';

  @override
  String get leaveDiscussionGroup => 'مغادرة مجموعة النقاش';

  @override
  String get disbandGroup => 'حل المجموعة';

  @override
  String get groupProfileTitle => 'معلومات المجموعة';

  @override
  String get groupAvatar => 'صورة المجموعة';

  @override
  String get avatar => 'الصورة الرمزية';

  @override
  String get changeAvatar => 'تغيير الصورة الرمزية';

  @override
  String get shoot => 'التقاط صورة';

  @override
  String get album => 'الألبوم';

  @override
  String get defaultAvatar => 'الصورة الرمزية الافتراضية';

  @override
  String get groupName => 'اسم المجموعة';

  @override
  String get editName => 'تعديل الاسم';

  @override
  String get editDescription => 'تعديل الوصف';

  @override
  String get discussionGroupName => 'اسم مجموعة النقاش';

  @override
  String get groupIntroduction => 'تعريف المجموعة';

  @override
  String get save => 'حفظ';

  @override
  String get done => 'تم';

  @override
  String get groupId => 'معرف المجموعة';

  @override
  String get groupType => 'نوع المجموعة';

  @override
  String get advancedGroup => 'مجموعة متقدمة';

  @override
  String get discussionGroup => 'مجموعة نقاش';

  @override
  String get uploadFromAlbum => 'الرفع من الألبوم';

  @override
  String get presetAvatarHint => 'أو اختر صورة جاهزة';

  @override
  String get operationFailed => 'Operation failed';

  @override
  String get groupIdCopied => 'تم نسخ معرف المجموعة';

  @override
  String get add => 'إضافة';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get confirm => 'تأكيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get settingTitle => 'الإعدادات';

  @override
  String get mySettingTitle => 'إعداداتي';

  @override
  String get permissionTitle => 'الأذونات';

  @override
  String get groupDismissed => 'تم حل هذه المجموعة';

  @override
  String get groupRemoved => 'تمت إزالتك من هذه المجموعة';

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
