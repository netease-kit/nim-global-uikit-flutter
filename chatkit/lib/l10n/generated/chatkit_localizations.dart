import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'chatkit_localizations_ar.dart';
import 'chatkit_localizations_en.dart';
import 'chatkit_localizations_fr.dart';
import 'chatkit_localizations_ja.dart';
import 'chatkit_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ChatKitLocalizations
/// returned by `ChatKitLocalizations.of(context)`.
///
/// Applications need to include `ChatKitLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/chatkit_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ChatKitLocalizations.localizationsDelegates,
///   supportedLocales: ChatKitLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the ChatKitLocalizations.supportedLocales
/// property.
abstract class ChatKitLocalizations {
  ChatKitLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ChatKitLocalizations? of(BuildContext context) {
    return Localizations.of<ChatKitLocalizations>(
        context, ChatKitLocalizations);
  }

  static const LocalizationsDelegate<ChatKitLocalizations> delegate =
      _ChatKitLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
    Locale('ja'),
    Locale('zh')
  ];

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @noConversationSelected.
  ///
  /// In en, this message translates to:
  /// **'No conversation selected'**
  String get noConversationSelected;

  /// No description provided for @conversationId.
  ///
  /// In en, this message translates to:
  /// **'Conversation ID'**
  String get conversationId;

  /// No description provided for @conversationType.
  ///
  /// In en, this message translates to:
  /// **'Conversation type'**
  String get conversationType;

  /// No description provided for @noMessages.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessages;

  /// No description provided for @pinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get pinnedMessages;

  /// No description provided for @noPinnedMessages.
  ///
  /// In en, this message translates to:
  /// **'No marked messages'**
  String get noPinnedMessages;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorites'**
  String get noFavorites;

  /// No description provided for @searchMessages.
  ///
  /// In en, this message translates to:
  /// **'Search messages'**
  String get searchMessages;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchHint;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noSearchResults;

  /// No description provided for @forwardedMessages.
  ///
  /// In en, this message translates to:
  /// **'Forwarded messages'**
  String get forwardedMessages;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @noImage.
  ///
  /// In en, this message translates to:
  /// **'No image'**
  String get noImage;

  /// No description provided for @failedToLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video'**
  String get failedToLoadVideo;

  /// No description provided for @voiceCall.
  ///
  /// In en, this message translates to:
  /// **'Voice call'**
  String get voiceCall;

  /// No description provided for @videoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get videoCall;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get photo;

  /// Quote summary: imageMessage
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get imageMessage;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// Camera chooser: capture a still photo
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// Camera chooser: record a video
  ///
  /// In en, this message translates to:
  /// **'Record Video'**
  String get recordVideo;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @stickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get stickers;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @recall.
  ///
  /// In en, this message translates to:
  /// **'Recall'**
  String get recall;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unmark'**
  String get unpin;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @translate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translate;

  /// No description provided for @hideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide translation'**
  String get hideTranslation;

  /// No description provided for @voiceToText.
  ///
  /// In en, this message translates to:
  /// **'Voice to text'**
  String get voiceToText;

  /// No description provided for @react.
  ///
  /// In en, this message translates to:
  /// **'React'**
  String get react;

  /// No description provided for @forwardOneByOne.
  ///
  /// In en, this message translates to:
  /// **'Forward one by one'**
  String get forwardOneByOne;

  /// No description provided for @mergeForward.
  ///
  /// In en, this message translates to:
  /// **'Merge and forward'**
  String get mergeForward;

  /// No description provided for @forward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get forward;

  /// No description provided for @typing.
  ///
  /// In en, this message translates to:
  /// **'typing...'**
  String get typing;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @messageReadStatus.
  ///
  /// In en, this message translates to:
  /// **'Message Read Status'**
  String get messageReadStatus;

  /// Read tab with the number of members who read the message
  ///
  /// In en, this message translates to:
  /// **'Read ({count})'**
  String readCount(int count);

  /// Unread tab with the number of members who have not read
  ///
  /// In en, this message translates to:
  /// **'Unread ({count})'**
  String unreadCount(int count);

  /// No description provided for @allRead.
  ///
  /// In en, this message translates to:
  /// **'All read'**
  String get allRead;

  /// No description provided for @allUnread.
  ///
  /// In en, this message translates to:
  /// **'All unread'**
  String get allUnread;

  /// Group chat header subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String groupMembers(int count);

  /// Merged forward card: number of forwarded messages
  ///
  /// In en, this message translates to:
  /// **'{count} messages'**
  String messageCount(int count);

  /// No description provided for @chatHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat history'**
  String get chatHistory;

  /// No description provided for @messageRecalled.
  ///
  /// In en, this message translates to:
  /// **'Message recalled'**
  String get messageRecalled;

  /// Quote summary: the quoted message cannot be loaded
  ///
  /// In en, this message translates to:
  /// **'Message recalled or deleted'**
  String get messageUnavailable;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageHint;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Load failed'**
  String get loadFailed;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'Selected {count}'**
  String selectedCount(int count);

  /// No description provided for @forwardSelectionLimit.
  ///
  /// In en, this message translates to:
  /// **'Select no more than {count} messages'**
  String forwardSelectionLimit(int count);

  /// No description provided for @cannotForwardMessages.
  ///
  /// In en, this message translates to:
  /// **'Some selected messages cannot be forwarded'**
  String get cannotForwardMessages;

  /// No description provided for @confirmDeleteMessages.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} selected messages?'**
  String confirmDeleteMessages(int count);

  /// No description provided for @locateMessage.
  ///
  /// In en, this message translates to:
  /// **'Locate message'**
  String get locateMessage;

  /// No description provided for @copySuccess.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copySuccess;

  /// No description provided for @forwardTranslation.
  ///
  /// In en, this message translates to:
  /// **'Forward translation'**
  String get forwardTranslation;

  /// Chat settings page: chatSettings
  ///
  /// In en, this message translates to:
  /// **'Chat settings'**
  String get chatSettings;

  /// Chat settings page: mark
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mark;

  /// Chat settings page: messageReminder
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get messageReminder;

  /// Chat settings page: pinChat
  ///
  /// In en, this message translates to:
  /// **'Pin chat'**
  String get pinChat;

  /// Chat settings page: blockList
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockList;

  /// Chat settings page: inviteMembers
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get inviteMembers;

  /// Chat settings page: settingsLoadFailed
  ///
  /// In en, this message translates to:
  /// **'Could not load settings'**
  String get settingsLoadFailed;

  /// Voice recording: voiceTooShort
  ///
  /// In en, this message translates to:
  /// **'Hold for at least one second'**
  String get voiceTooShort;

  /// Voice recording: voiceMaxReached
  ///
  /// In en, this message translates to:
  /// **'Up to one minute'**
  String get voiceMaxReached;

  /// Long-press menu: more
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// Quote summary: voiceMessage
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get voiceMessage;

  /// Quote summary: locationMessage
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationMessage;

  /// Quote summary: otherMessage
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get otherMessage;

  /// Quote summary: replyingTo
  ///
  /// In en, this message translates to:
  /// **'Replying to {name}'**
  String replyingTo(String name);

  /// Quote summary: stickerMessage
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get stickerMessage;

  /// Quote summary: callMessage
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callMessage;

  /// Quote summary: current user
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get me;

  /// @ picker: mention every group member
  ///
  /// In en, this message translates to:
  /// **'All Member'**
  String get mentionAll;

  /// No description provided for @groupMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get groupMembersTitle;

  /// Members card header count
  ///
  /// In en, this message translates to:
  /// **'{count} Members'**
  String groupMemberCount(int count);

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @myNicknameInGroup.
  ///
  /// In en, this message translates to:
  /// **'My nickname in the group'**
  String get myNicknameInGroup;

  /// No description provided for @groupMute.
  ///
  /// In en, this message translates to:
  /// **'Group mute'**
  String get groupMute;

  /// No description provided for @inviteOthers.
  ///
  /// In en, this message translates to:
  /// **'Invite others'**
  String get inviteOthers;

  /// No description provided for @editGroupInfo.
  ///
  /// In en, this message translates to:
  /// **'Edit group info'**
  String get editGroupInfo;

  /// No description provided for @requireInviteeConsent.
  ///
  /// In en, this message translates to:
  /// **'Require invitee\'s consent?'**
  String get requireInviteeConsent;

  /// No description provided for @everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get everyone;

  /// No description provided for @admins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get admins;

  /// No description provided for @administrator.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get administrator;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get leaveGroup;

  /// No description provided for @leaveDiscussionGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave Discussion Group'**
  String get leaveDiscussionGroup;

  /// No description provided for @disbandGroup.
  ///
  /// In en, this message translates to:
  /// **'Disband Group'**
  String get disbandGroup;

  /// No description provided for @groupProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Info'**
  String get groupProfileTitle;

  /// No description provided for @groupAvatar.
  ///
  /// In en, this message translates to:
  /// **'Group Avatar'**
  String get groupAvatar;

  /// No description provided for @avatar.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatar;

  /// No description provided for @changeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change Avatar'**
  String get changeAvatar;

  /// No description provided for @shoot.
  ///
  /// In en, this message translates to:
  /// **'Shoot'**
  String get shoot;

  /// No description provided for @album.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get album;

  /// No description provided for @defaultAvatar.
  ///
  /// In en, this message translates to:
  /// **'Default Avatar'**
  String get defaultAvatar;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit Name'**
  String get editName;

  /// No description provided for @editDescription.
  ///
  /// In en, this message translates to:
  /// **'Edit Description'**
  String get editDescription;

  /// No description provided for @discussionGroupName.
  ///
  /// In en, this message translates to:
  /// **'Discussion Group Name'**
  String get discussionGroupName;

  /// No description provided for @groupIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Group Introduction'**
  String get groupIntroduction;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @groupId.
  ///
  /// In en, this message translates to:
  /// **'Group ID'**
  String get groupId;

  /// No description provided for @groupType.
  ///
  /// In en, this message translates to:
  /// **'Group type'**
  String get groupType;

  /// No description provided for @advancedGroup.
  ///
  /// In en, this message translates to:
  /// **'Advanced group'**
  String get advancedGroup;

  /// No description provided for @discussionGroup.
  ///
  /// In en, this message translates to:
  /// **'Discussion group'**
  String get discussionGroup;

  /// No description provided for @uploadFromAlbum.
  ///
  /// In en, this message translates to:
  /// **'Upload from album'**
  String get uploadFromAlbum;

  /// No description provided for @presetAvatarHint.
  ///
  /// In en, this message translates to:
  /// **'Or pick a preset avatar'**
  String get presetAvatarHint;

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed'**
  String get operationFailed;

  /// No description provided for @groupIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Group ID copied'**
  String get groupIdCopied;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @settingTitle.
  ///
  /// In en, this message translates to:
  /// **'Setting'**
  String get settingTitle;

  /// No description provided for @mySettingTitle.
  ///
  /// In en, this message translates to:
  /// **'My Setting'**
  String get mySettingTitle;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get permissionTitle;

  /// No description provided for @groupDismissed.
  ///
  /// In en, this message translates to:
  /// **'This group has been disbanded'**
  String get groupDismissed;

  /// No description provided for @groupRemoved.
  ///
  /// In en, this message translates to:
  /// **'You have been removed from this group'**
  String get groupRemoved;

  /// No description provided for @mediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get mediaTitle;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @noMedia.
  ///
  /// In en, this message translates to:
  /// **'No media yet'**
  String get noMedia;

  /// No description provided for @noDocuments.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get noDocuments;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @pinned.
  ///
  /// In en, this message translates to:
  /// **'Marked'**
  String get pinned;

  /// Pinned message footer: the user who pinned the message
  ///
  /// In en, this message translates to:
  /// **'{name} Marked'**
  String pinnedBy(String name);

  /// No description provided for @messagesTab.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTab;

  /// No description provided for @documentsTab.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTab;

  /// No description provided for @photosVideosTab.
  ///
  /// In en, this message translates to:
  /// **'Photos/Videos'**
  String get photosVideosTab;

  /// No description provided for @searchMessagesPrompt.
  ///
  /// In en, this message translates to:
  /// **'Search Messages'**
  String get searchMessagesPrompt;

  /// No description provided for @saveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saveSuccess;

  /// No description provided for @saveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get saveFailed;

  /// No description provided for @chatMutedHint.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get chatMutedHint;

  /// No description provided for @chatNotificationUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown notification'**
  String get chatNotificationUnknown;

  /// No description provided for @chatNotificationSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get chatNotificationSeparator;

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} invited {members} to join the group'**
  String chatNotificationTeamInvite(String user, String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} invited {members} to join the discussion group'**
  String chatNotificationDiscussionInvite(String user, String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{members} have been removed from the group'**
  String chatNotificationTeamRemove(String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{members} have been removed from the discussion group'**
  String chatNotificationDiscussionRemove(String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} left the group'**
  String chatNotificationTeamLeave(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} left the discussion group'**
  String chatNotificationDiscussionLeave(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} disbanded the group'**
  String chatNotificationTeamDismiss(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'Manager approved {members}\'s request to join'**
  String chatNotificationJoinApproved(String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} transferred group ownership to {members}'**
  String chatNotificationOwnerTransferred(String user, String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{member} was set as manager'**
  String chatNotificationManagerAdded(String member);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{member} was removed as manager'**
  String chatNotificationManagerRemoved(String member);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} accepted {members}\'s invitation to join'**
  String chatNotificationInviteAccepted(String user, String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{members} was muted by the manager'**
  String chatNotificationMuted(String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{members} was unmuted by the manager'**
  String chatNotificationUnmuted(String members);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} updated the group name to \"{name}\"'**
  String chatNotificationNameUpdated(String user, String name);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} updated the group description'**
  String chatNotificationIntroUpdated(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'Group announcement changed to {notice}'**
  String chatNotificationAnnouncementUpdated(String notice);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} enabled join approval'**
  String chatNotificationJoinModeApply(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} disabled join approval'**
  String chatNotificationJoinModeFree(String user);

  /// No description provided for @chatNotificationJoinModeInviteOnly.
  ///
  /// In en, this message translates to:
  /// **'Group join permission changed: nobody can apply to join'**
  String get chatNotificationJoinModeInviteOnly;

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'Group extension updated to {value}'**
  String chatNotificationExtensionUpdated(String value);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} updated the group avatar'**
  String chatNotificationAvatarUpdated(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} updated the invite permission to \"{permission}\"'**
  String chatNotificationInviteScopeUpdated(String user, String permission);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} updated the group info permission to \"{permission}\"'**
  String chatNotificationInfoScopeUpdated(String user, String permission);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} enabled approval for group invitations'**
  String chatNotificationInviteeApprovalOn(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'{user} disabled approval for group invitations'**
  String chatNotificationInviteeApprovalOff(String user);

  /// Team notification
  ///
  /// In en, this message translates to:
  /// **'Group extension edit permission changed to {permission}'**
  String chatNotificationExtensionScopeUpdated(String permission);

  /// No description provided for @chatNotificationMuteAll.
  ///
  /// In en, this message translates to:
  /// **'Group mute enabled'**
  String get chatNotificationMuteAll;

  /// No description provided for @chatNotificationUnmuteAll.
  ///
  /// In en, this message translates to:
  /// **'Group mute disabled'**
  String get chatNotificationUnmuteAll;

  /// No description provided for @chatNotificationAitAllEveryone.
  ///
  /// In en, this message translates to:
  /// **'@all permission updated to everyone'**
  String get chatNotificationAitAllEveryone;

  /// No description provided for @chatNotificationAitAllManagers.
  ///
  /// In en, this message translates to:
  /// **'@all permission updated to owner and admins'**
  String get chatNotificationAitAllManagers;
}

class _ChatKitLocalizationsDelegate
    extends LocalizationsDelegate<ChatKitLocalizations> {
  const _ChatKitLocalizationsDelegate();

  @override
  Future<ChatKitLocalizations> load(Locale locale) {
    return SynchronousFuture<ChatKitLocalizations>(
        lookupChatKitLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_ChatKitLocalizationsDelegate old) => false;
}

ChatKitLocalizations lookupChatKitLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return ChatKitLocalizationsAr();
    case 'en':
      return ChatKitLocalizationsEn();
    case 'fr':
      return ChatKitLocalizationsFr();
    case 'ja':
      return ChatKitLocalizationsJa();
    case 'zh':
      return ChatKitLocalizationsZh();
  }

  throw FlutterError(
      'ChatKitLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
