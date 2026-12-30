import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'conversation_kit_localizations_ar.dart';
import 'conversation_kit_localizations_en.dart';
import 'conversation_kit_localizations_fr.dart';
import 'conversation_kit_localizations_ja.dart';
import 'conversation_kit_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ConversationKitLocalizations
/// returned by `ConversationKitLocalizations.of(context)`.
///
/// Applications need to include `ConversationKitLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/conversation_kit_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ConversationKitLocalizations.localizationsDelegates,
///   supportedLocales: ConversationKitLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ConversationKitLocalizations.supportedLocales
/// property.
abstract class ConversationKitLocalizations {
  ConversationKitLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ConversationKitLocalizations? of(BuildContext context) {
    return Localizations.of<ConversationKitLocalizations>(
        context, ConversationKitLocalizations);
  }

  static const LocalizationsDelegate<ConversationKitLocalizations> delegate =
      _ConversationKitLocalizationsDelegate();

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

  /// No description provided for @conversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get openChat;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @searchMessage.
  ///
  /// In en, this message translates to:
  /// **'Search Message'**
  String get searchMessage;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @addFriend.
  ///
  /// In en, this message translates to:
  /// **'Add Friend'**
  String get addFriend;

  /// No description provided for @joinGroup.
  ///
  /// In en, this message translates to:
  /// **'Join Group'**
  String get joinGroup;

  /// No description provided for @discussionGroup.
  ///
  /// In en, this message translates to:
  /// **'Discussion Group'**
  String get discussionGroup;

  /// No description provided for @advancedGroup.
  ///
  /// In en, this message translates to:
  /// **'Advanced Group'**
  String get advancedGroup;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @mute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// No description provided for @unmute.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmute;

  /// No description provided for @deleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete Conversation'**
  String get deleteConversation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get deleteConversationTitle;

  /// No description provided for @deleteConversationMessage.
  ///
  /// In en, this message translates to:
  /// **'This conversation and its messages will be removed.'**
  String get deleteConversationMessage;

  /// No description provided for @deleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Chat'**
  String get deleteChatTitle;

  /// No description provided for @deleteChatMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the chat with {title}?'**
  String deleteChatMessage(String title);

  /// No description provided for @mentionedMe.
  ///
  /// In en, this message translates to:
  /// **'Mentioned you'**
  String get mentionedMe;

  /// No description provided for @messageImage.
  ///
  /// In en, this message translates to:
  /// **'[Image]'**
  String get messageImage;

  /// No description provided for @messageAudio.
  ///
  /// In en, this message translates to:
  /// **'[Voice]'**
  String get messageAudio;

  /// No description provided for @messageVideo.
  ///
  /// In en, this message translates to:
  /// **'[Video]'**
  String get messageVideo;

  /// No description provided for @messageFile.
  ///
  /// In en, this message translates to:
  /// **'[File]'**
  String get messageFile;

  /// No description provided for @messageCall.
  ///
  /// In en, this message translates to:
  /// **'[Call]'**
  String get messageCall;

  /// No description provided for @messageVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'[Voice call]'**
  String get messageVoiceCall;

  /// No description provided for @messageVideoCall.
  ///
  /// In en, this message translates to:
  /// **'[Video call]'**
  String get messageVideoCall;

  /// No description provided for @messageNotification.
  ///
  /// In en, this message translates to:
  /// **'[Notification]'**
  String get messageNotification;

  /// No description provided for @messageTip.
  ///
  /// In en, this message translates to:
  /// **'[Tip]'**
  String get messageTip;

  /// No description provided for @messageLocation.
  ///
  /// In en, this message translates to:
  /// **'[Location]'**
  String get messageLocation;

  /// No description provided for @messageCustom.
  ///
  /// In en, this message translates to:
  /// **'[Message]'**
  String get messageCustom;

  /// No description provided for @messageRevoked.
  ///
  /// In en, this message translates to:
  /// **'[Message recalled]'**
  String get messageRevoked;

  /// No description provided for @messageUnsupported.
  ///
  /// In en, this message translates to:
  /// **'[Unsupported message]'**
  String get messageUnsupported;

  /// No description provided for @emptyConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get emptyConversations;

  /// No description provided for @emptyConversationsHint.
  ///
  /// In en, this message translates to:
  /// **'Start a chat to see it here.'**
  String get emptyConversationsHint;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load conversations'**
  String get loadFailed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @networkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Network unavailable. Please check your connection.'**
  String get networkUnavailable;

  /// No description provided for @pinFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update the pinned state'**
  String get pinFailed;

  /// No description provided for @muteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update the mute state'**
  String get muteFailed;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete the conversation'**
  String get deleteFailed;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @searchNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Search is coming soon.'**
  String get searchNotAvailable;
}

class _ConversationKitLocalizationsDelegate
    extends LocalizationsDelegate<ConversationKitLocalizations> {
  const _ConversationKitLocalizationsDelegate();

  @override
  Future<ConversationKitLocalizations> load(Locale locale) {
    return SynchronousFuture<ConversationKitLocalizations>(
        lookupConversationKitLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_ConversationKitLocalizationsDelegate old) => false;
}

ConversationKitLocalizations lookupConversationKitLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return ConversationKitLocalizationsAr();
    case 'en':
      return ConversationKitLocalizationsEn();
    case 'fr':
      return ConversationKitLocalizationsFr();
    case 'ja':
      return ConversationKitLocalizationsJa();
    case 'zh':
      return ConversationKitLocalizationsZh();
  }

  throw FlutterError(
      'ConversationKitLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
