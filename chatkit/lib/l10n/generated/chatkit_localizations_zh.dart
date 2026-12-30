// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'chatkit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class ChatKitLocalizationsZh extends ChatKitLocalizations {
  ChatKitLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get chat => '聊天';

  @override
  String get noConversationSelected => '未选择会话';

  @override
  String get conversationId => '会话 ID';

  @override
  String get conversationType => '会话类型';

  @override
  String get noMessages => '暂无消息';

  @override
  String get pinnedMessages => '标记';

  @override
  String get noPinnedMessages => '暂无标记消息';

  @override
  String get favorites => '收藏';

  @override
  String get noFavorites => '暂无收藏';

  @override
  String get searchMessages => '搜索聊天记录';

  @override
  String get searchHint => '搜索';

  @override
  String get noSearchResults => '没有结果';

  @override
  String get forwardedMessages => '合并转发';

  @override
  String get video => '视频';

  @override
  String get noImage => '没有图片';

  @override
  String get failedToLoadVideo => '视频加载失败';

  @override
  String get voiceCall => '语音通话';

  @override
  String get videoCall => '视频通话';

  @override
  String get photo => '相册';

  @override
  String get imageMessage => '图片';

  @override
  String get camera => '拍照';

  @override
  String get takePhoto => '拍摄照片';

  @override
  String get recordVideo => '拍摄视频';

  @override
  String get file => '文件';

  @override
  String get stickers => '贴图';

  @override
  String get select => '选择';

  @override
  String get copy => '复制';

  @override
  String get reply => '回复';

  @override
  String get recall => '撤回';

  @override
  String get delete => '删除';

  @override
  String get pin => '标记';

  @override
  String get unpin => '取消标记';

  @override
  String get favorite => '收藏';

  @override
  String get translate => '翻译';

  @override
  String get hideTranslation => '隐藏译文';

  @override
  String get voiceToText => '语音转文字';

  @override
  String get react => '表情回复';

  @override
  String get forwardOneByOne => '逐条转发';

  @override
  String get mergeForward => '合并转发';

  @override
  String get forward => '转发';

  @override
  String get typing => '正在输入...';

  @override
  String get read => '已读';

  @override
  String get unread => '未读';

  @override
  String get messageReadStatus => '消息阅读状态';

  @override
  String readCount(int count) {
    return '已读 ($count)';
  }

  @override
  String unreadCount(int count) {
    return '未读 ($count)';
  }

  @override
  String get allRead => '全部已读';

  @override
  String get allUnread => '全部未读';

  @override
  String groupMembers(int count) {
    return '$count 位成员';
  }

  @override
  String messageCount(int count) {
    return '$count 条消息';
  }

  @override
  String get chatHistory => '聊天记录';

  @override
  String get messageRecalled => '消息已撤回';

  @override
  String get messageUnavailable => '消息已撤回或删除';

  @override
  String get messageHint => '输入消息';

  @override
  String get loadFailed => '加载失败';

  @override
  String get send => '发送';

  @override
  String selectedCount(int count) {
    return '已选 $count 项';
  }

  @override
  String forwardSelectionLimit(int count) {
    return '最多选择 $count 条消息';
  }

  @override
  String get cannotForwardMessages => '部分选中的消息不可转发';

  @override
  String confirmDeleteMessages(int count) {
    return '确定删除已选的 $count 条消息吗？';
  }

  @override
  String get locateMessage => '定位到聊天';

  @override
  String get copySuccess => '已复制';

  @override
  String get forwardTranslation => '转发译文';

  @override
  String get chatSettings => '聊天设置';

  @override
  String get mark => '标记';

  @override
  String get messageReminder => '开启消息提醒';

  @override
  String get pinChat => '聊天置顶';

  @override
  String get blockList => '加入黑名单';

  @override
  String get inviteMembers => '邀请';

  @override
  String get settingsLoadFailed => '设置加载失败';

  @override
  String get voiceTooShort => '录音至少需要 1 秒';

  @override
  String get voiceMaxReached => '最长 1 分钟';

  @override
  String get more => '更多';

  @override
  String get voiceMessage => '语音';

  @override
  String get locationMessage => '位置';

  @override
  String get otherMessage => '消息';

  @override
  String replyingTo(String name) {
    return '回复 $name';
  }

  @override
  String get stickerMessage => '表情';

  @override
  String get callMessage => '通话';

  @override
  String get me => '我';

  @override
  String get mentionAll => '所有人';

  @override
  String get groupMembersTitle => '群成员';

  @override
  String groupMemberCount(int count) {
    return '$count 位成员';
  }

  @override
  String get history => '聊天记录';

  @override
  String get notifications => '消息通知';

  @override
  String get myNicknameInGroup => '我的群昵称';

  @override
  String get groupMute => '全员禁言';

  @override
  String get inviteOthers => '邀请权限';

  @override
  String get editGroupInfo => '修改群资料';

  @override
  String get requireInviteeConsent => '邀请需对方同意';

  @override
  String get everyone => '所有人';

  @override
  String get admins => '管理员及以上';

  @override
  String get administrator => '管理员';

  @override
  String get leaveGroup => '退出群聊';

  @override
  String get leaveDiscussionGroup => '退出讨论组';

  @override
  String get disbandGroup => '解散群聊';

  @override
  String get groupProfileTitle => '群资料';

  @override
  String get groupAvatar => '群头像';

  @override
  String get avatar => '头像';

  @override
  String get changeAvatar => '更换头像';

  @override
  String get shoot => '拍摄';

  @override
  String get album => '相册';

  @override
  String get defaultAvatar => '默认头像';

  @override
  String get groupName => '群名称';

  @override
  String get editName => '修改名称';

  @override
  String get editDescription => '修改群介绍';

  @override
  String get discussionGroupName => '讨论组名称';

  @override
  String get groupIntroduction => '群介绍';

  @override
  String get save => '保存';

  @override
  String get done => '完成';

  @override
  String get groupId => '群号';

  @override
  String get groupType => '群类型';

  @override
  String get advancedGroup => '高级群';

  @override
  String get discussionGroup => '讨论组';

  @override
  String get uploadFromAlbum => '从相册选择';

  @override
  String get presetAvatarHint => '或选择预设头像';

  @override
  String get operationFailed => '操作失败';

  @override
  String get groupIdCopied => '群号已复制';

  @override
  String get add => '添加';

  @override
  String get comingSoon => '敬请期待';

  @override
  String get confirm => '确认';

  @override
  String get cancel => '取消';

  @override
  String get settingTitle => '设置';

  @override
  String get mySettingTitle => '我的设置';

  @override
  String get permissionTitle => '权限';

  @override
  String get groupDismissed => '该群已解散';

  @override
  String get groupRemoved => '你已被移出该群';

  @override
  String get mediaTitle => '媒体';

  @override
  String get documentsTitle => '文档';

  @override
  String get noMedia => '暂无媒体';

  @override
  String get noDocuments => '暂无文档';

  @override
  String get retry => '重试';

  @override
  String get pinned => '已标记';

  @override
  String pinnedBy(String name) {
    return '$name 标记';
  }

  @override
  String get messagesTab => '消息';

  @override
  String get documentsTab => '文档';

  @override
  String get photosVideosTab => '图片/视频';

  @override
  String get searchMessagesPrompt => '搜索消息';

  @override
  String get saveSuccess => '已保存';

  @override
  String get saveFailed => '保存失败';

  @override
  String get chatMutedHint => '当前群主设置为禁言';

  @override
  String get chatNotificationUnknown => '未知通知';

  @override
  String get chatNotificationSeparator => '、';

  @override
  String chatNotificationTeamInvite(String user, String members) {
    return '$user 邀请$members加入群组';
  }

  @override
  String chatNotificationDiscussionInvite(String user, String members) {
    return '$user邀请$members加入讨论组';
  }

  @override
  String chatNotificationTeamRemove(String members) {
    return '$members已被移出群';
  }

  @override
  String chatNotificationDiscussionRemove(String members) {
    return '$members已被移出讨论组';
  }

  @override
  String chatNotificationTeamLeave(String user) {
    return '$user 退出了群聊';
  }

  @override
  String chatNotificationDiscussionLeave(String user) {
    return '$user离开了讨论组';
  }

  @override
  String chatNotificationTeamDismiss(String user) {
    return '$user解散了群';
  }

  @override
  String chatNotificationJoinApproved(String members) {
    return '管理员通过用户$members的入群申请';
  }

  @override
  String chatNotificationOwnerTransferred(String user, String members) {
    return '$user将群转移给$members';
  }

  @override
  String chatNotificationManagerAdded(String member) {
    return '$member被任命为管理员';
  }

  @override
  String chatNotificationManagerRemoved(String member) {
    return '$member被撤销管理员身份';
  }

  @override
  String chatNotificationInviteAccepted(String user, String members) {
    return '$user接受了$members的入群邀请';
  }

  @override
  String chatNotificationMuted(String members) {
    return '$members被管理员禁言';
  }

  @override
  String chatNotificationUnmuted(String members) {
    return '$members被管理员解除禁言';
  }

  @override
  String chatNotificationNameUpdated(String user, String name) {
    return '$user 更新群名称为\"$name\"';
  }

  @override
  String chatNotificationIntroUpdated(String user) {
    return '$user 更新了群介绍';
  }

  @override
  String chatNotificationAnnouncementUpdated(String notice) {
    return '群公告变更为$notice';
  }

  @override
  String chatNotificationJoinModeApply(String user) {
    return '$user开启了入群审核';
  }

  @override
  String chatNotificationJoinModeFree(String user) {
    return '$user关闭了入群审核';
  }

  @override
  String get chatNotificationJoinModeInviteOnly => '群身份验证权限更新为不容许任何人申请加入';

  @override
  String chatNotificationExtensionUpdated(String value) {
    return '扩展字段被更新为$value';
  }

  @override
  String chatNotificationAvatarUpdated(String user) {
    return '$user 更新了群头像';
  }

  @override
  String chatNotificationInviteScopeUpdated(String user, String permission) {
    return '$user 更新了群权限\"邀请他人权限\"为\"$permission\"';
  }

  @override
  String chatNotificationInfoScopeUpdated(String user, String permission) {
    return '$user 更新了群权限\"群资料修改权限\"为\"$permission\"';
  }

  @override
  String chatNotificationInviteeApprovalOn(String user) {
    return '$user开启了入群邀请需要同意';
  }

  @override
  String chatNotificationInviteeApprovalOff(String user) {
    return '$user关闭了入群邀请需要同意';
  }

  @override
  String chatNotificationExtensionScopeUpdated(String permission) {
    return '群扩展字段修改权限被更新为$permission';
  }

  @override
  String get chatNotificationMuteAll => '群禁言已开启';

  @override
  String get chatNotificationUnmuteAll => '群禁言已关闭';

  @override
  String get chatNotificationAitAllEveryone => '@所有人权限更新为所有人';

  @override
  String get chatNotificationAitAllManagers => '@所有人权限更新为群主和管理员';
}
