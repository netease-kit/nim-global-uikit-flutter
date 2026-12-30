// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'conversation_kit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class ConversationKitLocalizationsZh extends ConversationKitLocalizations {
  ConversationKitLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get conversations => '会话';

  @override
  String get openChat => '打开聊天';

  @override
  String get chatTitle => '聊天';

  @override
  String get searchMessage => '搜索消息';

  @override
  String get friends => '好友';

  @override
  String get addFriend => '添加好友';

  @override
  String get joinGroup => '加入群组';

  @override
  String get discussionGroup => '讨论组';

  @override
  String get advancedGroup => '高级群';

  @override
  String get pin => '置顶';

  @override
  String get unpin => '取消置顶';

  @override
  String get mute => '免打扰';

  @override
  String get unmute => '取消免打扰';

  @override
  String get deleteConversation => '删除会话';

  @override
  String get cancel => '取消';

  @override
  String get delete => '删除';

  @override
  String get deleteConversationTitle => '删除会话？';

  @override
  String get deleteConversationMessage => '该会话及其消息将被删除。';

  @override
  String get deleteChatTitle => '删除聊天';

  @override
  String deleteChatMessage(String title) {
    return '确定要删除与$title的聊天吗？';
  }

  @override
  String get mentionedMe => '有人@我';

  @override
  String get messageImage => '[图片]';

  @override
  String get messageAudio => '[语音]';

  @override
  String get messageVideo => '[视频]';

  @override
  String get messageFile => '[文件]';

  @override
  String get messageCall => '[通话]';

  @override
  String get messageVoiceCall => '[语音通话]';

  @override
  String get messageVideoCall => '[视频通话]';

  @override
  String get messageNotification => '[通知]';

  @override
  String get messageTip => '[提示]';

  @override
  String get messageLocation => '[位置]';

  @override
  String get messageCustom => '[消息]';

  @override
  String get messageRevoked => '[消息已撤回]';

  @override
  String get messageUnsupported => '[暂不支持的消息]';

  @override
  String get emptyConversations => '暂无会话';

  @override
  String get emptyConversationsHint => '开始聊天后，会话会显示在这里。';

  @override
  String get loadFailed => '会话加载失败';

  @override
  String get retry => '重试';

  @override
  String get networkUnavailable => '网络不可用，请检查网络连接。';

  @override
  String get pinFailed => '置顶操作失败';

  @override
  String get muteFailed => '免打扰操作失败';

  @override
  String get deleteFailed => '删除会话失败';

  @override
  String get loading => '加载中...';

  @override
  String get searchNotAvailable => '搜索功能即将上线。';
}
