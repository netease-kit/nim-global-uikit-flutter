// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';

import 'contact_kit_localizations.dart';

/// A localized string overlay for the generated ContactKitLocalizations resource.
///
/// Only zero-argument getters are overridden. Parameterized messages keep the
/// generated plural/placeholder behavior and are forwarded to the base locale.
class ContactKitLocalizationsOverride extends ContactKitLocalizations {
  ContactKitLocalizationsOverride(this._base, this.overrides)
      : super(_base.localeName);

  final ContactKitLocalizations _base;
  final Map<String, String> overrides;

  String _text(String key, String fallback) => overrides[key] ?? fallback;

  @override
  String get contacts => _text('contacts', _base.contacts);

  @override
  String get addFriend => _text('addFriend', _base.addFriend);

  @override
  String get joinGroup => _text('joinGroup', _base.joinGroup);

  @override
  String get discussionGroup => _text('discussionGroup', _base.discussionGroup);

  @override
  String get advancedGroup => _text('advancedGroup', _base.advancedGroup);

  @override
  String get addFriendHint => _text('addFriendHint', _base.addFriendHint);

  @override
  String get joinGroupHint => _text('joinGroupHint', _base.joinGroupHint);

  @override
  String get discussionGroupHint =>
      _text('discussionGroupHint', _base.discussionGroupHint);

  @override
  String get advancedGroupHint =>
      _text('advancedGroupHint', _base.advancedGroupHint);

  @override
  String get maxMembersLabel => _text('maxMembersLabel', _base.maxMembersLabel);

  @override
  String get searchContacts => _text('searchContacts', _base.searchContacts);

  @override
  String get newContacts => _text('newContacts', _base.newContacts);

  @override
  String get blacklist => _text('blacklist', _base.blacklist);

  @override
  String get myGroups => _text('myGroups', _base.myGroups);

  @override
  String get notification => _text('notification', _base.notification);

  @override
  String get noContacts => _text('noContacts', _base.noContacts);

  @override
  String get noContactsHint => _text('noContactsHint', _base.noContactsHint);

  @override
  String get loadFailed => _text('loadFailed', _base.loadFailed);

  @override
  String get retry => _text('retry', _base.retry);

  @override
  String get networkUnavailable =>
      _text('networkUnavailable', _base.networkUnavailable);

  @override
  String get myProfileTitle => _text('myProfileTitle', _base.myProfileTitle);

  @override
  String get myProfilePlaceholder =>
      _text('myProfilePlaceholder', _base.myProfilePlaceholder);

  @override
  String get notificationsTitle =>
      _text('notificationsTitle', _base.notificationsTitle);

  @override
  String get friendVerificationTab =>
      _text('friendVerificationTab', _base.friendVerificationTab);

  @override
  String get teamVerificationTab =>
      _text('teamVerificationTab', _base.teamVerificationTab);

  @override
  String get accept => _text('accept', _base.accept);

  @override
  String get reject => _text('reject', _base.reject);

  @override
  String get clearAll => _text('clearAll', _base.clearAll);

  @override
  String get clearConfirmTitle =>
      _text('clearConfirmTitle', _base.clearConfirmTitle);

  @override
  String get clearConfirmMessage =>
      _text('clearConfirmMessage', _base.clearConfirmMessage);

  @override
  String get clear => _text('clear', _base.clear);

  @override
  String get accepted => _text('accepted', _base.accepted);

  @override
  String get rejected => _text('rejected', _base.rejected);

  @override
  String get expired => _text('expired', _base.expired);

  @override
  String get emptyVerifications =>
      _text('emptyVerifications', _base.emptyVerifications);

  @override
  String get requestAddFriend =>
      _text('requestAddFriend', _base.requestAddFriend);

  @override
  String get requestJoinTeam => _text('requestJoinTeam', _base.requestJoinTeam);

  @override
  String get requestJoinTeamInvitation =>
      _text('requestJoinTeamInvitation', _base.requestJoinTeamInvitation);

  @override
  String get teamJoinApplicationRejected =>
      _text('teamJoinApplicationRejected', _base.teamJoinApplicationRejected);

  @override
  String get teamJoinInvitationRejected =>
      _text('teamJoinInvitationRejected', _base.teamJoinInvitationRejected);

  @override
  String get operationFailed => _text('operationFailed', _base.operationFailed);

  @override
  String get verificationGreeting =>
      _text('verificationGreeting', _base.verificationGreeting);

  @override
  String get addFriendTitle => _text('addFriendTitle', _base.addFriendTitle);

  @override
  String get accountIdHint => _text('accountIdHint', _base.accountIdHint);

  @override
  String get searchButton => _text('searchButton', _base.searchButton);

  @override
  String get userNotFound => _text('userNotFound', _base.userNotFound);

  @override
  String get searchFailed => _text('searchFailed', _base.searchFailed);

  @override
  String get blacklistTitle => _text('blacklistTitle', _base.blacklistTitle);

  @override
  String get unblock => _text('unblock', _base.unblock);

  @override
  String get addToBlacklist => _text('addToBlacklist', _base.addToBlacklist);

  @override
  String get emptyBlacklist => _text('emptyBlacklist', _base.emptyBlacklist);

  @override
  String get block => _text('block', _base.block);

  @override
  String get profileTitle => _text('profileTitle', _base.profileTitle);

  @override
  String get accountIdLabel => _text('accountIdLabel', _base.accountIdLabel);

  @override
  String get nicknameLabel => _text('nicknameLabel', _base.nicknameLabel);

  @override
  String get birthdayLabel => _text('birthdayLabel', _base.birthdayLabel);

  @override
  String get mobileLabel => _text('mobileLabel', _base.mobileLabel);

  @override
  String get emailLabel => _text('emailLabel', _base.emailLabel);

  @override
  String get signatureLabel => _text('signatureLabel', _base.signatureLabel);

  @override
  String get remarkLabel => _text('remarkLabel', _base.remarkLabel);

  @override
  String get sendMessage => _text('sendMessage', _base.sendMessage);

  @override
  String get profileVideoAction =>
      _text('profileVideoAction', _base.profileVideoAction);

  @override
  String get profileAudioAction =>
      _text('profileAudioAction', _base.profileAudioAction);

  @override
  String get removeFriend => _text('removeFriend', _base.removeFriend);

  @override
  String get deleteFriendConfirmTitle =>
      _text('deleteFriendConfirmTitle', _base.deleteFriendConfirmTitle);

  @override
  String get deleteFriendConfirmMessage =>
      _text('deleteFriendConfirmMessage', _base.deleteFriendConfirmMessage);

  @override
  String get editRemark => _text('editRemark', _base.editRemark);

  @override
  String get remarkHint => _text('remarkHint', _base.remarkHint);

  @override
  String get save => _text('save', _base.save);

  @override
  String get blockUser => _text('blockUser', _base.blockUser);

  @override
  String get unblockUser => _text('unblockUser', _base.unblockUser);

  @override
  String get myGroupsTitle => _text('myGroupsTitle', _base.myGroupsTitle);

  @override
  String get teamProfileTitle =>
      _text('teamProfileTitle', _base.teamProfileTitle);

  @override
  String get teamIdLabel => _text('teamIdLabel', _base.teamIdLabel);

  @override
  String get ownerLabel => _text('ownerLabel', _base.ownerLabel);

  @override
  String get memberCountLabel =>
      _text('memberCountLabel', _base.memberCountLabel);

  @override
  String get chatButton => _text('chatButton', _base.chatButton);

  @override
  String get applyJoin => _text('applyJoin', _base.applyJoin);

  @override
  String get teamNotFound => _text('teamNotFound', _base.teamNotFound);

  @override
  String get emptyTeams => _text('emptyTeams', _base.emptyTeams);

  @override
  String get teamSearchTitle => _text('teamSearchTitle', _base.teamSearchTitle);

  @override
  String get teamIdHint => _text('teamIdHint', _base.teamIdHint);

  @override
  String get teamSearchHint => _text('teamSearchHint', _base.teamSearchHint);

  @override
  String get teamIdPrefix => _text('teamIdPrefix', _base.teamIdPrefix);

  @override
  String get request => _text('request', _base.request);

  @override
  String get groupOwner => _text('groupOwner', _base.groupOwner);

  @override
  String get joinGroupRequest =>
      _text('joinGroupRequest', _base.joinGroupRequest);

  @override
  String get joinRequestSent => _text('joinRequestSent', _base.joinRequestSent);

  @override
  String get selectorTitle => _text('selectorTitle', _base.selectorTitle);

  @override
  String get selectedLabel => _text('selectedLabel', _base.selectedLabel);

  @override
  String get recentChatsTab => _text('recentChatsTab', _base.recentChatsTab);

  @override
  String get friendsTab => _text('friendsTab', _base.friendsTab);

  @override
  String get myGroupsTab => _text('myGroupsTab', _base.myGroupsTab);

  @override
  String get noSelectableContacts =>
      _text('noSelectableContacts', _base.noSelectableContacts);

  @override
  String get confirmSelection =>
      _text('confirmSelection', _base.confirmSelection);

  @override
  String get send => _text('send', _base.send);

  @override
  String get writeMessage => _text('writeMessage', _base.writeMessage);

  @override
  String get maxSelectionReached =>
      _text('maxSelectionReached', _base.maxSelectionReached);

  @override
  String get searchTitle => _text('searchTitle', _base.searchTitle);

  @override
  String get searchHint => _text('searchHint', _base.searchHint);

  @override
  String get noSearchResults => _text('noSearchResults', _base.noSearchResults);

  @override
  String get searchPeopleTitle =>
      _text('searchPeopleTitle', _base.searchPeopleTitle);

  @override
  String get searchPeopleHint =>
      _text('searchPeopleHint', _base.searchPeopleHint);

  @override
  String get accountIdPrefix => _text('accountIdPrefix', _base.accountIdPrefix);

  @override
  String get friendRequestSent =>
      _text('friendRequestSent', _base.friendRequestSent);

  @override
  String get groupInvalidTitle =>
      _text('groupInvalidTitle', _base.groupInvalidTitle);

  @override
  String get groupInvalidMessage =>
      _text('groupInvalidMessage', _base.groupInvalidMessage);

  @override
  String get cancel => _text('cancel', _base.cancel);

  @override
  String get confirm => _text('confirm', _base.confirm);

  @override
  String get delete => _text('delete', _base.delete);

  @override
  String get done => _text('done', _base.done);

  @override
  String get selectMembersTitle =>
      _text('selectMembersTitle', _base.selectMembersTitle);

  @override
  String get createGroupChat => _text('createGroupChat', _base.createGroupChat);

  @override
  String get groupName => _text('groupName', _base.groupName);

  @override
  String get groupNameHint => _text('groupNameHint', _base.groupNameHint);

  @override
  String get members => _text('members', _base.members);

  @override
  String get avatar => _text('avatar', _base.avatar);

  @override
  String get changeAvatar => _text('changeAvatar', _base.changeAvatar);

  @override
  String get shoot => _text('shoot', _base.shoot);

  @override
  String get album => _text('album', _base.album);

  @override
  String get defaultAvatar => _text('defaultAvatar', _base.defaultAvatar);

  @override
  String get memberNameSeparator =>
      _text('memberNameSeparator', _base.memberNameSeparator);

  @override
  String get basicInformation =>
      _text('basicInformation', _base.basicInformation);

  @override
  String get moreAction => _text('moreAction', _base.moreAction);

  @override
  String get mediaLabel => _text('mediaLabel', _base.mediaLabel);

  @override
  String get documentsLabel => _text('documentsLabel', _base.documentsLabel);

  @override
  String get pinnedMessageLabel =>
      _text('pinnedMessageLabel', _base.pinnedMessageLabel);

  @override
  String blockConfirmTitle(String name) => _base.blockConfirmTitle(name);

  @override
  String unblockConfirmTitle(String name) => _base.unblockConfirmTitle(name);

  @override
  String selectedMembersTitle(int count) => _base.selectedMembersTitle(count);

  @override
  String addMemberTitle(int count) => _base.addMemberTitle(count);
}

/// Delegate that wraps the generated locale with host-provided string values.
///
/// Put this delegate before ContactKitLocalizations.delegate in MaterialApp.localizationsDelegates.
class ContactKitLocalizationsOverrideDelegate
    extends LocalizationsDelegate<ContactKitLocalizations> {
  const ContactKitLocalizationsOverrideDelegate(
      [this.overrides = const <String, String>{}]);

  final Map<String, String> overrides;

  @override
  bool isSupported(Locale locale) =>
      ContactKitLocalizations.delegate.isSupported(locale);

  @override
  Future<ContactKitLocalizations> load(Locale locale) async {
    final base = await ContactKitLocalizations.delegate.load(locale);
    return ContactKitLocalizationsOverride(base, overrides);
  }

  @override
  bool shouldReload(covariant ContactKitLocalizationsOverrideDelegate old) =>
      old.overrides != overrides;
}
