// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'conversation_kit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class ConversationKitLocalizationsFr extends ConversationKitLocalizations {
  ConversationKitLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get conversations => 'Conversations';

  @override
  String get openChat => 'Open Chat';

  @override
  String get chatTitle => 'Chat';

  @override
  String get searchMessage => 'Search Message';

  @override
  String get friends => 'Friends';

  @override
  String get addFriend => 'Add Friend';

  @override
  String get joinGroup => 'Join Group';

  @override
  String get discussionGroup => 'Discussion Group';

  @override
  String get advancedGroup => 'Advanced Group';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => 'Unpin';

  @override
  String get mute => 'Mute';

  @override
  String get unmute => 'Unmute';

  @override
  String get deleteConversation => 'Delete Conversation';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteConversationTitle => 'Delete conversation?';

  @override
  String get deleteConversationMessage =>
      'This conversation and its messages will be removed.';

  @override
  String get deleteChatTitle => 'Delete Chat';

  @override
  String deleteChatMessage(String title) {
    return 'Are you sure you want to delete the chat with $title?';
  }

  @override
  String get mentionedMe => 'Vous a mentionné';

  @override
  String get messageImage => '[Image]';

  @override
  String get messageAudio => '[Voice]';

  @override
  String get messageVideo => '[Video]';

  @override
  String get messageFile => '[File]';

  @override
  String get messageCall => '[Call]';

  @override
  String get messageVoiceCall => '[Voice call]';

  @override
  String get messageVideoCall => '[Video call]';

  @override
  String get messageNotification => '[Notification]';

  @override
  String get messageTip => '[Tip]';

  @override
  String get messageLocation => '[Location]';

  @override
  String get messageCustom => '[Message]';

  @override
  String get messageRevoked => '[Message recalled]';

  @override
  String get messageUnsupported => '[Unsupported message]';

  @override
  String get emptyConversations => 'No conversations yet';

  @override
  String get emptyConversationsHint => 'Start a chat to see it here.';

  @override
  String get loadFailed => 'Failed to load conversations';

  @override
  String get retry => 'Retry';

  @override
  String get networkUnavailable =>
      'Network unavailable. Please check your connection.';

  @override
  String get pinFailed => 'Failed to update the pinned state';

  @override
  String get muteFailed => 'Failed to update the mute state';

  @override
  String get deleteFailed => 'Failed to delete the conversation';

  @override
  String get loading => 'Loading...';

  @override
  String get searchNotAvailable => 'Search is coming soon.';
}
