// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';

import 'chatkit_localizations.dart';

/// A localized string overlay for the generated ChatKitLocalizations resource.
///
/// Only zero-argument getters are overridden. Parameterized messages keep the
/// generated plural/placeholder behavior and are forwarded to the base locale.
class ChatKitLocalizationsOverride extends ChatKitLocalizations {
  ChatKitLocalizationsOverride(this._base, this.overrides)
      : super(_base.localeName);

  final ChatKitLocalizations _base;
  final Map<String, String> overrides;

  String _text(String key, String fallback) => overrides[key] ?? fallback;

  @override
  String get chat => _text('chat', _base.chat);

  @override
  String get noConversationSelected =>
      _text('noConversationSelected', _base.noConversationSelected);

  @override
  String get conversationId => _text('conversationId', _base.conversationId);

  @override
  String get conversationType =>
      _text('conversationType', _base.conversationType);

  @override
  String get noMessages => _text('noMessages', _base.noMessages);

  @override
  String get pinnedMessages => _text('pinnedMessages', _base.pinnedMessages);

  @override
  String get noPinnedMessages =>
      _text('noPinnedMessages', _base.noPinnedMessages);

  @override
  String get favorites => _text('favorites', _base.favorites);

  @override
  String get noFavorites => _text('noFavorites', _base.noFavorites);

  @override
  String get searchMessages => _text('searchMessages', _base.searchMessages);

  @override
  String get searchHint => _text('searchHint', _base.searchHint);

  @override
  String get noSearchResults => _text('noSearchResults', _base.noSearchResults);

  @override
  String get forwardedMessages =>
      _text('forwardedMessages', _base.forwardedMessages);

  @override
  String get video => _text('video', _base.video);

  @override
  String get noImage => _text('noImage', _base.noImage);

  @override
  String get failedToLoadVideo =>
      _text('failedToLoadVideo', _base.failedToLoadVideo);

  @override
  String get voiceCall => _text('voiceCall', _base.voiceCall);

  @override
  String get videoCall => _text('videoCall', _base.videoCall);

  @override
  String get photo => _text('photo', _base.photo);

  @override
  String get imageMessage => _text('imageMessage', _base.imageMessage);

  @override
  String get camera => _text('camera', _base.camera);

  @override
  String get takePhoto => _text('takePhoto', _base.takePhoto);

  @override
  String get recordVideo => _text('recordVideo', _base.recordVideo);

  @override
  String get file => _text('file', _base.file);

  @override
  String get stickers => _text('stickers', _base.stickers);

  @override
  String get select => _text('select', _base.select);

  @override
  String get copy => _text('copy', _base.copy);

  @override
  String get reply => _text('reply', _base.reply);

  @override
  String get recall => _text('recall', _base.recall);

  @override
  String get delete => _text('delete', _base.delete);

  @override
  String get pin => _text('pin', _base.pin);

  @override
  String get unpin => _text('unpin', _base.unpin);

  @override
  String get favorite => _text('favorite', _base.favorite);

  @override
  String get translate => _text('translate', _base.translate);

  @override
  String get hideTranslation => _text('hideTranslation', _base.hideTranslation);

  @override
  String get voiceToText => _text('voiceToText', _base.voiceToText);

  @override
  String get react => _text('react', _base.react);

  @override
  String get forwardOneByOne => _text('forwardOneByOne', _base.forwardOneByOne);

  @override
  String get mergeForward => _text('mergeForward', _base.mergeForward);

  @override
  String get forward => _text('forward', _base.forward);

  @override
  String get typing => _text('typing', _base.typing);

  @override
  String get read => _text('read', _base.read);

  @override
  String get unread => _text('unread', _base.unread);

  @override
  String get messageReadStatus =>
      _text('messageReadStatus', _base.messageReadStatus);

  @override
  String readCount(int count) => _base.readCount(count);

  @override
  String unreadCount(int count) => _base.unreadCount(count);

  @override
  String get allRead => _text('allRead', _base.allRead);

  @override
  String get allUnread => _text('allUnread', _base.allUnread);

  @override
  String get chatHistory => _text('chatHistory', _base.chatHistory);

  @override
  String get messageRecalled => _text('messageRecalled', _base.messageRecalled);

  @override
  String get messageUnavailable =>
      _text('messageUnavailable', _base.messageUnavailable);

  @override
  String get messageHint => _text('messageHint', _base.messageHint);

  @override
  String get loadFailed => _text('loadFailed', _base.loadFailed);

  @override
  String get send => _text('send', _base.send);

  @override
  String get cannotForwardMessages =>
      _text('cannotForwardMessages', _base.cannotForwardMessages);

  @override
  String get locateMessage => _text('locateMessage', _base.locateMessage);

  @override
  String get copySuccess => _text('copySuccess', _base.copySuccess);

  @override
  String get forwardTranslation =>
      _text('forwardTranslation', _base.forwardTranslation);

  @override
  String get chatSettings => _text('chatSettings', _base.chatSettings);

  @override
  String get mark => _text('mark', _base.mark);

  @override
  String get messageReminder => _text('messageReminder', _base.messageReminder);

  @override
  String get pinChat => _text('pinChat', _base.pinChat);

  @override
  String get blockList => _text('blockList', _base.blockList);

  @override
  String get inviteMembers => _text('inviteMembers', _base.inviteMembers);

  @override
  String get settingsLoadFailed =>
      _text('settingsLoadFailed', _base.settingsLoadFailed);

  @override
  String get voiceTooShort => _text('voiceTooShort', _base.voiceTooShort);

  @override
  String get voiceMaxReached => _text('voiceMaxReached', _base.voiceMaxReached);

  @override
  String get more => _text('more', _base.more);

  @override
  String get voiceMessage => _text('voiceMessage', _base.voiceMessage);

  @override
  String get locationMessage => _text('locationMessage', _base.locationMessage);

  @override
  String get otherMessage => _text('otherMessage', _base.otherMessage);

  @override
  String get stickerMessage => _text('stickerMessage', _base.stickerMessage);

  @override
  String get callMessage => _text('callMessage', _base.callMessage);

  @override
  String get me => _text('me', _base.me);

  @override
  String get mentionAll => _text('mentionAll', _base.mentionAll);

  @override
  String get groupMembersTitle =>
      _text('groupMembersTitle', _base.groupMembersTitle);

  @override
  String get history => _text('history', _base.history);

  @override
  String get notifications => _text('notifications', _base.notifications);

  @override
  String get myNicknameInGroup =>
      _text('myNicknameInGroup', _base.myNicknameInGroup);

  @override
  String get groupMute => _text('groupMute', _base.groupMute);

  @override
  String get inviteOthers => _text('inviteOthers', _base.inviteOthers);

  @override
  String get editGroupInfo => _text('editGroupInfo', _base.editGroupInfo);

  @override
  String get requireInviteeConsent =>
      _text('requireInviteeConsent', _base.requireInviteeConsent);

  @override
  String get everyone => _text('everyone', _base.everyone);

  @override
  String get admins => _text('admins', _base.admins);

  @override
  String get administrator => _text('administrator', _base.administrator);

  @override
  String get leaveGroup => _text('leaveGroup', _base.leaveGroup);

  @override
  String get leaveDiscussionGroup =>
      _text('leaveDiscussionGroup', _base.leaveDiscussionGroup);

  @override
  String get disbandGroup => _text('disbandGroup', _base.disbandGroup);

  @override
  String get groupProfileTitle =>
      _text('groupProfileTitle', _base.groupProfileTitle);

  @override
  String get groupAvatar => _text('groupAvatar', _base.groupAvatar);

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
  String get groupName => _text('groupName', _base.groupName);

  @override
  String get editName => _text('editName', _base.editName);

  @override
  String get editDescription => _text('editDescription', _base.editDescription);

  @override
  String get discussionGroupName =>
      _text('discussionGroupName', _base.discussionGroupName);

  @override
  String get groupIntroduction =>
      _text('groupIntroduction', _base.groupIntroduction);

  @override
  String get save => _text('save', _base.save);

  @override
  String get done => _text('done', _base.done);

  @override
  String get groupId => _text('groupId', _base.groupId);

  @override
  String get groupType => _text('groupType', _base.groupType);

  @override
  String get advancedGroup => _text('advancedGroup', _base.advancedGroup);

  @override
  String get discussionGroup => _text('discussionGroup', _base.discussionGroup);

  @override
  String get uploadFromAlbum => _text('uploadFromAlbum', _base.uploadFromAlbum);

  @override
  String get presetAvatarHint =>
      _text('presetAvatarHint', _base.presetAvatarHint);

  @override
  String get operationFailed => _text('operationFailed', _base.operationFailed);

  @override
  String get groupIdCopied => _text('groupIdCopied', _base.groupIdCopied);

  @override
  String get add => _text('add', _base.add);

  @override
  String get comingSoon => _text('comingSoon', _base.comingSoon);

  @override
  String get confirm => _text('confirm', _base.confirm);

  @override
  String get cancel => _text('cancel', _base.cancel);

  @override
  String get settingTitle => _text('settingTitle', _base.settingTitle);

  @override
  String get mySettingTitle => _text('mySettingTitle', _base.mySettingTitle);

  @override
  String get permissionTitle => _text('permissionTitle', _base.permissionTitle);

  @override
  String get groupDismissed => _text('groupDismissed', _base.groupDismissed);

  @override
  String get groupRemoved => _text('groupRemoved', _base.groupRemoved);

  @override
  String get mediaTitle => _text('mediaTitle', _base.mediaTitle);

  @override
  String get documentsTitle => _text('documentsTitle', _base.documentsTitle);

  @override
  String get noMedia => _text('noMedia', _base.noMedia);

  @override
  String get noDocuments => _text('noDocuments', _base.noDocuments);

  @override
  String get retry => _text('retry', _base.retry);

  @override
  String get pinned => _text('pinned', _base.pinned);

  @override
  String get messagesTab => _text('messagesTab', _base.messagesTab);

  @override
  String get documentsTab => _text('documentsTab', _base.documentsTab);

  @override
  String get photosVideosTab => _text('photosVideosTab', _base.photosVideosTab);

  @override
  String get searchMessagesPrompt =>
      _text('searchMessagesPrompt', _base.searchMessagesPrompt);

  @override
  String get saveSuccess => _text('saveSuccess', _base.saveSuccess);

  @override
  String get saveFailed => _text('saveFailed', _base.saveFailed);

  @override
  String get chatMutedHint => _text('chatMutedHint', _base.chatMutedHint);

  @override
  String get chatNotificationUnknown =>
      _text('chatNotificationUnknown', _base.chatNotificationUnknown);

  @override
  String get chatNotificationSeparator =>
      _text('chatNotificationSeparator', _base.chatNotificationSeparator);

  @override
  String get chatNotificationJoinModeInviteOnly => _text(
      'chatNotificationJoinModeInviteOnly',
      _base.chatNotificationJoinModeInviteOnly);

  @override
  String get chatNotificationMuteAll =>
      _text('chatNotificationMuteAll', _base.chatNotificationMuteAll);

  @override
  String get chatNotificationUnmuteAll =>
      _text('chatNotificationUnmuteAll', _base.chatNotificationUnmuteAll);

  @override
  String get chatNotificationAitAllEveryone => _text(
      'chatNotificationAitAllEveryone', _base.chatNotificationAitAllEveryone);

  @override
  String get chatNotificationAitAllManagers => _text(
      'chatNotificationAitAllManagers', _base.chatNotificationAitAllManagers);

  @override
  String groupMembers(int count) => _base.groupMembers(count);

  @override
  String messageCount(int count) => _base.messageCount(count);

  @override
  String selectedCount(int count) => _base.selectedCount(count);

  @override
  String forwardSelectionLimit(int count) => _base.forwardSelectionLimit(count);

  @override
  String confirmDeleteMessages(int count) => _base.confirmDeleteMessages(count);

  @override
  String replyingTo(String name) => _base.replyingTo(name);

  @override
  String groupMemberCount(int count) => _base.groupMemberCount(count);

  @override
  String pinnedBy(String name) => _base.pinnedBy(name);

  @override
  String chatNotificationTeamInvite(String user, String members) =>
      _base.chatNotificationTeamInvite(user, members);

  @override
  String chatNotificationDiscussionInvite(String user, String members) =>
      _base.chatNotificationDiscussionInvite(user, members);

  @override
  String chatNotificationTeamRemove(String members) =>
      _base.chatNotificationTeamRemove(members);

  @override
  String chatNotificationDiscussionRemove(String members) =>
      _base.chatNotificationDiscussionRemove(members);

  @override
  String chatNotificationTeamLeave(String user) =>
      _base.chatNotificationTeamLeave(user);

  @override
  String chatNotificationDiscussionLeave(String user) =>
      _base.chatNotificationDiscussionLeave(user);

  @override
  String chatNotificationTeamDismiss(String user) =>
      _base.chatNotificationTeamDismiss(user);

  @override
  String chatNotificationJoinApproved(String members) =>
      _base.chatNotificationJoinApproved(members);

  @override
  String chatNotificationOwnerTransferred(String user, String members) =>
      _base.chatNotificationOwnerTransferred(user, members);

  @override
  String chatNotificationManagerAdded(String member) =>
      _base.chatNotificationManagerAdded(member);

  @override
  String chatNotificationManagerRemoved(String member) =>
      _base.chatNotificationManagerRemoved(member);

  @override
  String chatNotificationInviteAccepted(String user, String members) =>
      _base.chatNotificationInviteAccepted(user, members);

  @override
  String chatNotificationMuted(String members) =>
      _base.chatNotificationMuted(members);

  @override
  String chatNotificationUnmuted(String members) =>
      _base.chatNotificationUnmuted(members);

  @override
  String chatNotificationNameUpdated(String user, String name) =>
      _base.chatNotificationNameUpdated(user, name);

  @override
  String chatNotificationIntroUpdated(String user) =>
      _base.chatNotificationIntroUpdated(user);

  @override
  String chatNotificationAnnouncementUpdated(String notice) =>
      _base.chatNotificationAnnouncementUpdated(notice);

  @override
  String chatNotificationJoinModeApply(String user) =>
      _base.chatNotificationJoinModeApply(user);

  @override
  String chatNotificationJoinModeFree(String user) =>
      _base.chatNotificationJoinModeFree(user);

  @override
  String chatNotificationExtensionUpdated(String value) =>
      _base.chatNotificationExtensionUpdated(value);

  @override
  String chatNotificationAvatarUpdated(String user) =>
      _base.chatNotificationAvatarUpdated(user);

  @override
  String chatNotificationInviteScopeUpdated(String user, String permission) =>
      _base.chatNotificationInviteScopeUpdated(user, permission);

  @override
  String chatNotificationInfoScopeUpdated(String user, String permission) =>
      _base.chatNotificationInfoScopeUpdated(user, permission);

  @override
  String chatNotificationInviteeApprovalOn(String user) =>
      _base.chatNotificationInviteeApprovalOn(user);

  @override
  String chatNotificationInviteeApprovalOff(String user) =>
      _base.chatNotificationInviteeApprovalOff(user);

  @override
  String chatNotificationExtensionScopeUpdated(String permission) =>
      _base.chatNotificationExtensionScopeUpdated(permission);
}

/// Delegate that wraps the generated locale with host-provided string values.
///
/// Put this delegate before ChatKitLocalizations.delegate in MaterialApp.localizationsDelegates.
class ChatKitLocalizationsOverrideDelegate
    extends LocalizationsDelegate<ChatKitLocalizations> {
  const ChatKitLocalizationsOverrideDelegate(
      [this.overrides = const <String, String>{}]);

  final Map<String, String> overrides;

  @override
  bool isSupported(Locale locale) =>
      ChatKitLocalizations.delegate.isSupported(locale);

  @override
  Future<ChatKitLocalizations> load(Locale locale) async {
    final base = await ChatKitLocalizations.delegate.load(locale);
    return ChatKitLocalizationsOverride(base, overrides);
  }

  @override
  bool shouldReload(covariant ChatKitLocalizationsOverrideDelegate old) =>
      old.overrides != overrides;
}
