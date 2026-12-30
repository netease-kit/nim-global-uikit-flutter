// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'chatkit_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class ChatKitLocalizationsFr extends ChatKitLocalizations {
  ChatKitLocalizationsFr([String locale = 'fr']) : super(locale);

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
  String get takePhoto => 'Prendre une photo';

  @override
  String get recordVideo => 'Enregistrer une vidéo';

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
  String get messageReadStatus => 'Statut de lecture du message';

  @override
  String readCount(int count) {
    return 'Lu ($count)';
  }

  @override
  String unreadCount(int count) {
    return 'Non lu ($count)';
  }

  @override
  String get allRead => 'Tout est lu';

  @override
  String get allUnread => 'Rien n\'est lu';

  @override
  String groupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
    );
    return '$_temp0';
  }

  @override
  String messageCount(int count) {
    return '$count messages';
  }

  @override
  String get chatHistory => 'Historique de discussion';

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
    return 'Sélectionnez au maximum $count messages';
  }

  @override
  String get cannotForwardMessages =>
      'Certains messages sélectionnés ne peuvent pas être transférés';

  @override
  String confirmDeleteMessages(int count) {
    return 'Supprimer les $count messages sélectionnés ?';
  }

  @override
  String get locateMessage => 'Localiser le message';

  @override
  String get copySuccess => 'Copié';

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
  String get mentionAll => 'Tous les membres';

  @override
  String get groupMembersTitle => 'Membres';

  @override
  String groupMemberCount(int count) {
    return '$count membres';
  }

  @override
  String get history => 'Historique';

  @override
  String get notifications => 'Notifications';

  @override
  String get myNicknameInGroup => 'Mon pseudonyme dans le groupe';

  @override
  String get groupMute => 'Sourdine du groupe';

  @override
  String get inviteOthers => 'Inviter des personnes';

  @override
  String get editGroupInfo => 'Modifier les infos du groupe';

  @override
  String get requireInviteeConsent => 'Demander l\'accord de l\'invité ?';

  @override
  String get everyone => 'Tout le monde';

  @override
  String get admins => 'Admins';

  @override
  String get administrator => 'Administrateur';

  @override
  String get leaveGroup => 'Quitter le groupe';

  @override
  String get leaveDiscussionGroup => 'Quitter le groupe de discussion';

  @override
  String get disbandGroup => 'Dissoudre le groupe';

  @override
  String get groupProfileTitle => 'Infos du groupe';

  @override
  String get groupAvatar => 'Avatar du groupe';

  @override
  String get avatar => 'Avatar';

  @override
  String get changeAvatar => 'Changer l\'avatar';

  @override
  String get shoot => 'Prendre une photo';

  @override
  String get album => 'Album';

  @override
  String get defaultAvatar => 'Avatar par défaut';

  @override
  String get groupName => 'Nom du groupe';

  @override
  String get editName => 'Modifier le nom';

  @override
  String get editDescription => 'Modifier la description';

  @override
  String get discussionGroupName => 'Nom du groupe de discussion';

  @override
  String get groupIntroduction => 'Présentation du groupe';

  @override
  String get save => 'Enregistrer';

  @override
  String get done => 'Terminé';

  @override
  String get groupId => 'ID du groupe';

  @override
  String get groupType => 'Type de groupe';

  @override
  String get advancedGroup => 'Groupe avancé';

  @override
  String get discussionGroup => 'Groupe de discussion';

  @override
  String get uploadFromAlbum => 'Importer depuis l\'album';

  @override
  String get presetAvatarHint => 'Ou choisissez un avatar prédéfini';

  @override
  String get operationFailed => 'Operation failed';

  @override
  String get groupIdCopied => 'ID du groupe copié';

  @override
  String get add => 'Ajouter';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get confirm => 'Confirmer';

  @override
  String get cancel => 'Annuler';

  @override
  String get settingTitle => 'Réglages';

  @override
  String get mySettingTitle => 'Mes réglages';

  @override
  String get permissionTitle => 'Autorisations';

  @override
  String get groupDismissed => 'Ce groupe a été dissous';

  @override
  String get groupRemoved => 'Vous avez été retiré de ce groupe';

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
