import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'contact_kit_localizations_ar.dart';
import 'contact_kit_localizations_en.dart';
import 'contact_kit_localizations_fr.dart';
import 'contact_kit_localizations_ja.dart';
import 'contact_kit_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of ContactKitLocalizations
/// returned by `ContactKitLocalizations.of(context)`.
///
/// Applications need to include `ContactKitLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/contact_kit_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: ContactKitLocalizations.localizationsDelegates,
///   supportedLocales: ContactKitLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the ContactKitLocalizations.supportedLocales
/// property.
abstract class ContactKitLocalizations {
  ContactKitLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static ContactKitLocalizations? of(BuildContext context) {
    return Localizations.of<ContactKitLocalizations>(
        context, ContactKitLocalizations);
  }

  static const LocalizationsDelegate<ContactKitLocalizations> delegate =
      _ContactKitLocalizationsDelegate();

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

  /// No description provided for @contacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contacts;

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

  /// No description provided for @addFriendHint.
  ///
  /// In en, this message translates to:
  /// **'User search will be available in a later release.'**
  String get addFriendHint;

  /// No description provided for @joinGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Group search will be available in a later release.'**
  String get joinGroupHint;

  /// No description provided for @discussionGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Contact selection will be available in a later release.'**
  String get discussionGroupHint;

  /// No description provided for @advancedGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Contact selection will be available in a later release.'**
  String get advancedGroupHint;

  /// No description provided for @maxMembersLabel.
  ///
  /// In en, this message translates to:
  /// **'Max members'**
  String get maxMembersLabel;

  /// No description provided for @searchContacts.
  ///
  /// In en, this message translates to:
  /// **'Search Contacts'**
  String get searchContacts;

  /// No description provided for @newContacts.
  ///
  /// In en, this message translates to:
  /// **'New Contacts'**
  String get newContacts;

  /// No description provided for @blacklist.
  ///
  /// In en, this message translates to:
  /// **'Blacklist'**
  String get blacklist;

  /// No description provided for @myGroups.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get myGroups;

  /// No description provided for @notification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notification;

  /// No description provided for @noContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get noContacts;

  /// No description provided for @noContactsHint.
  ///
  /// In en, this message translates to:
  /// **'Add a friend to see them here.'**
  String get noContactsHint;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load contacts'**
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

  /// No description provided for @myProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfileTitle;

  /// No description provided for @myProfilePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'My profile will be available in a later release.'**
  String get myProfilePlaceholder;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @friendVerificationTab.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendVerificationTab;

  /// No description provided for @teamVerificationTab.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get teamVerificationTab;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAll;

  /// No description provided for @clearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear verification messages?'**
  String get clearConfirmTitle;

  /// No description provided for @clearConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will remove all messages in this tab.'**
  String get clearConfirmMessage;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @emptyVerifications.
  ///
  /// In en, this message translates to:
  /// **'No verification messages'**
  String get emptyVerifications;

  /// No description provided for @requestAddFriend.
  ///
  /// In en, this message translates to:
  /// **'Requested to add you as a friend'**
  String get requestAddFriend;

  /// No description provided for @requestJoinTeam.
  ///
  /// In en, this message translates to:
  /// **'Requested to join the group'**
  String get requestJoinTeam;

  /// No description provided for @requestJoinTeamInvitation.
  ///
  /// In en, this message translates to:
  /// **'Invited you to join the group'**
  String get requestJoinTeamInvitation;

  /// No description provided for @teamJoinApplicationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected your request to join the group'**
  String get teamJoinApplicationRejected;

  /// No description provided for @teamJoinInvitationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected your invitation to join the group'**
  String get teamJoinInvitationRejected;

  /// No description provided for @operationFailed.
  ///
  /// In en, this message translates to:
  /// **'Operation failed'**
  String get operationFailed;

  /// No description provided for @verificationGreeting.
  ///
  /// In en, this message translates to:
  /// **'Nice to meet you，let\'s chat'**
  String get verificationGreeting;

  /// No description provided for @addFriendTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Friend'**
  String get addFriendTitle;

  /// No description provided for @accountIdHint.
  ///
  /// In en, this message translates to:
  /// **'Account ID'**
  String get accountIdHint;

  /// No description provided for @searchButton.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchButton;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get userNotFound;

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search failed'**
  String get searchFailed;

  /// No description provided for @blacklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Blacklist'**
  String get blacklistTitle;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @addToBlacklist.
  ///
  /// In en, this message translates to:
  /// **'Add to blacklist'**
  String get addToBlacklist;

  /// No description provided for @emptyBlacklist.
  ///
  /// In en, this message translates to:
  /// **'No blocked users'**
  String get emptyBlacklist;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @blockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block {name} ?'**
  String blockConfirmTitle(String name);

  /// No description provided for @unblockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name} ?'**
  String unblockConfirmTitle(String name);

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @accountIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Account ID'**
  String get accountIdLabel;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @birthdayLabel.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get birthdayLabel;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobileLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @signatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signatureLabel;

  /// No description provided for @remarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get remarkLabel;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get sendMessage;

  /// No description provided for @profileVideoAction.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get profileVideoAction;

  /// No description provided for @profileAudioAction.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get profileAudioAction;

  /// No description provided for @removeFriend.
  ///
  /// In en, this message translates to:
  /// **'Delete friend'**
  String get removeFriend;

  /// No description provided for @deleteFriendConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this friend?'**
  String get deleteFriendConfirmTitle;

  /// No description provided for @deleteFriendConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This friend will be removed from your contacts.'**
  String get deleteFriendConfirmMessage;

  /// No description provided for @editRemark.
  ///
  /// In en, this message translates to:
  /// **'Edit remark'**
  String get editRemark;

  /// No description provided for @remarkHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a remark'**
  String get remarkHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockUser;

  /// No description provided for @myGroupsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Groups'**
  String get myGroupsTitle;

  /// No description provided for @teamProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Group Profile'**
  String get teamProfileTitle;

  /// No description provided for @teamIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Group ID'**
  String get teamIdLabel;

  /// No description provided for @ownerLabel.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get ownerLabel;

  /// No description provided for @memberCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get memberCountLabel;

  /// No description provided for @chatButton.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatButton;

  /// No description provided for @applyJoin.
  ///
  /// In en, this message translates to:
  /// **'Apply to join'**
  String get applyJoin;

  /// No description provided for @teamNotFound.
  ///
  /// In en, this message translates to:
  /// **'Group not found'**
  String get teamNotFound;

  /// No description provided for @emptyTeams.
  ///
  /// In en, this message translates to:
  /// **'No groups yet'**
  String get emptyTeams;

  /// No description provided for @teamSearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search Group'**
  String get teamSearchTitle;

  /// No description provided for @teamIdHint.
  ///
  /// In en, this message translates to:
  /// **'Group ID'**
  String get teamIdHint;

  /// No description provided for @teamSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Group'**
  String get teamSearchHint;

  /// No description provided for @teamIdPrefix.
  ///
  /// In en, this message translates to:
  /// **'GroupID: '**
  String get teamIdPrefix;

  /// No description provided for @request.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get request;

  /// No description provided for @groupOwner.
  ///
  /// In en, this message translates to:
  /// **'Group Owner'**
  String get groupOwner;

  /// No description provided for @joinGroupRequest.
  ///
  /// In en, this message translates to:
  /// **'Join Group Request'**
  String get joinGroupRequest;

  /// No description provided for @joinRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get joinRequestSent;

  /// No description provided for @selectorTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Contacts'**
  String get selectorTitle;

  /// No description provided for @selectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedLabel;

  /// No description provided for @recentChatsTab.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get recentChatsTab;

  /// No description provided for @friendsTab.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friendsTab;

  /// No description provided for @myGroupsTab.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get myGroupsTab;

  /// No description provided for @noSelectableContacts.
  ///
  /// In en, this message translates to:
  /// **'No selectable contacts'**
  String get noSelectableContacts;

  /// No description provided for @confirmSelection.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmSelection;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @writeMessage.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get writeMessage;

  /// No description provided for @maxSelectionReached.
  ///
  /// In en, this message translates to:
  /// **'Selection limit reached'**
  String get maxSelectionReached;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search contacts or groups'**
  String get searchHint;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noSearchResults;

  /// No description provided for @searchPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'Search People'**
  String get searchPeopleTitle;

  /// No description provided for @searchPeopleHint.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchPeopleHint;

  /// No description provided for @accountIdPrefix.
  ///
  /// In en, this message translates to:
  /// **'ID: '**
  String get accountIdPrefix;

  /// No description provided for @friendRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Friend request sent'**
  String get friendRequestSent;

  /// No description provided for @groupInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'Group unavailable'**
  String get groupInvalidTitle;

  /// No description provided for @groupInvalidMessage.
  ///
  /// In en, this message translates to:
  /// **'This group is no longer available.'**
  String get groupInvalidMessage;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @selectMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Members'**
  String get selectMembersTitle;

  /// No description provided for @selectedMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Selected Member {count}'**
  String selectedMembersTitle(int count);

  /// No description provided for @addMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Member {count}'**
  String addMemberTitle(int count);

  /// No description provided for @createGroupChat.
  ///
  /// In en, this message translates to:
  /// **'Create Group Chat'**
  String get createGroupChat;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @groupNameHint.
  ///
  /// In en, this message translates to:
  /// **'Group Name (Optional)'**
  String get groupNameHint;

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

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

  /// No description provided for @memberNameSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get memberNameSeparator;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @moreAction.
  ///
  /// In en, this message translates to:
  /// **'More action'**
  String get moreAction;

  /// No description provided for @mediaLabel.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get mediaLabel;

  /// No description provided for @documentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsLabel;

  /// No description provided for @pinnedMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get pinnedMessageLabel;
}

class _ContactKitLocalizationsDelegate
    extends LocalizationsDelegate<ContactKitLocalizations> {
  const _ContactKitLocalizationsDelegate();

  @override
  Future<ContactKitLocalizations> load(Locale locale) {
    return SynchronousFuture<ContactKitLocalizations>(
        lookupContactKitLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_ContactKitLocalizationsDelegate old) => false;
}

ContactKitLocalizations lookupContactKitLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return ContactKitLocalizationsAr();
    case 'en':
      return ContactKitLocalizationsEn();
    case 'fr':
      return ContactKitLocalizationsFr();
    case 'ja':
      return ContactKitLocalizationsJa();
    case 'zh':
      return ContactKitLocalizationsZh();
  }

  throw FlutterError(
      'ContactKitLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
