// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:path_provider/path_provider.dart';

import 'package:nim_core_v2/nim_core.dart';

import 'mention_codec.dart';
import 'message_mapper.dart';
import 'models.dart';
import 'reaction_emoji.dart';

/// Loads and mutates chat messages through the UI Kit data layer.
/// Optional capability for repositories that can expand a domestic merged
/// forward file into the original messages.
abstract interface class ChatMergedForwardRepository {
  Future<List<ChatMessage>> loadMergedMessages(String rawPayload);
}

abstract interface class ChatMessageRepository {
  Future<ChatMessagePage> loadHistory({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  });

  Future<ChatMessagePage> loadMore({
    required String conversationId,
    required ChatMessageAnchor anchor,
    int limit = 30,
  });

  Future<ChatMessage> send(ChatSendRequest request);

  Future<void> resend(String messageId);

  Future<void> delete(String messageId, {bool onlyLocal = false});

  Future<void> recall(String messageId);

  Future<void> addReaction(String messageId, String emoji);

  Future<void> removeReaction(String messageId, String emoji);

  Future<ChatMessage?> loadMessage(String messageId);

  Future<void> forwardMessage(String messageId, String targetConversationId);

  Future<void> forwardMessages(
    List<String> messageIds,
    String targetConversationId, {
    bool merge = false,
  });

  Stream<ChatMessageEvent> get events;

  Stream<ChatMessageProgress> get progress;
}

class _MergedForwardPayload {
  const _MergedForwardPayload({required this.title, required this.data});

  final String title;
  final Map<String, dynamic> data;
}

/// NIM-backed [ChatMessageRepository].
class NimChatMessageRepository
    implements ChatMessageRepository, ChatMergedForwardRepository {
  NimChatMessageRepository({
    MessageService? messageService,
    bool Function()? readReceiptEnabled,
  })  : _service = messageService ?? NimCore.instance.messageService,
        _readReceiptEnabled = readReceiptEnabled ?? _alwaysEnabled {
    _bind();
  }

  static bool _alwaysEnabled() => true;

  final MessageService _service;
  final bool Function() _readReceiptEnabled;
  final _events = StreamController<ChatMessageEvent>.broadcast();
  final _progress = StreamController<ChatMessageProgress>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];
  bool _disposed = false;

  void _bind() {
    _subscriptions.add(
      _service.onReceiveMessages.listen((messages) {
        if (_disposed) return;
        for (final message in messages) {
          _events.add(
            ChatMessageReceived(
              message.conversationId ?? '',
              ChatMessageMapper.fromNim(message),
            ),
          );
        }
      }),
    );
    _subscriptions.add(
      _service.onReceiveMessagesModified.listen((messages) {
        if (_disposed) return;
        for (final message in messages) {
          final id = message.messageClientId;
          if (id == null) {
            continue;
          }
          _events.add(
            ChatMessageUpdated(
              message.conversationId ?? '',
              ChatMessageMapper.fromNim(message),
            ),
          );
        }
      }),
    );
    _subscriptions.add(
      _service.onSendMessage.listen((message) {
        if (_disposed) return;
        _events.add(
          ChatMessageUpdated(
            message.conversationId ?? '',
            ChatMessageMapper.fromNim(message),
          ),
        );
      }),
    );
    _subscriptions.add(
      _service.onMessageRevokeNotifications.listen((notifications) {
        if (_disposed) return;
        for (final notification in notifications) {
          final refer = notification.messageRefer;
          final id = refer?.messageClientId ?? refer?.messageServerId;
          if (id == null) {
            continue;
          }
          _events.add(ChatMessageRevoked(refer?.conversationId ?? '', id));
        }
      }),
    );
    _subscriptions.add(
      _service.onMessageDeletedNotifications.listen((notifications) {
        if (_disposed) return;
        for (final notification in notifications) {
          final refer = notification.messageRefer;
          final id = refer?.messageClientId ?? refer?.messageServerId;
          if (id == null) {
            continue;
          }
          _events.add(ChatMessageDeleted(refer?.conversationId ?? '', id));
        }
      }),
    );
    _subscriptions.add(
      _service.onSendMessageProgress.listen((value) {
        if (_disposed) return;
        final id = value.messageClientId;
        if (id == null) {
          return;
        }
        _progress.add(
          ChatMessageProgress(
            messageId: id,
            progress: (value.progress ?? 0).toDouble(),
            status: ChatAttachmentStatus.uploading,
          ),
        );
      }),
    );
    _subscriptions.add(
      _service.onMessageQuickCommentNotification.listen((notification) {
        if (_disposed) return;
        final comment = notification.quickComment;
        final refer = comment?.messageRefer;
        if (comment == null || refer == null) {
          return;
        }
        final operation = notification.operationType;
        final added = operation == NIMMessageQuickCommentType.add;
        if (!added && operation != NIMMessageQuickCommentType.remove) {
          return;
        }
        final index = comment.index;
        final emoji = index == null ? null : ChatReactionEmoji.byIndex[index];
        final operatorId = comment.operatorId;
        final conversationId = refer.conversationId;
        if (emoji == null ||
            operatorId == null ||
            operatorId.isEmpty ||
            conversationId == null ||
            conversationId.isEmpty) {
          return;
        }
        final clientId = refer.messageClientId;
        final serverId = refer.messageServerId;
        final hasClient = clientId != null && clientId.isNotEmpty;
        final hasServer =
            serverId != null && serverId.isNotEmpty && serverId != '-1';
        if (!hasClient && !hasServer) {
          return;
        }
        _events.add(
          ChatMessageReactionChanged(
            conversationId,
            messageId: hasClient ? clientId : null,
            serverMessageId: hasServer ? serverId : null,
            emoji: emoji,
            operatorId: operatorId,
            added: added,
          ),
        );
      }),
    );
  }

  @override
  Future<ChatMessagePage> loadHistory({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    final option = NIMMessageListOption(
      conversationId: conversationId,
      limit: limit,
      direction: NIMQueryDirection.desc,
    );
    final anchorMessage = await _anchorMessage(anchor);
    if (anchorMessage != null) {
      option.anchorMessage = anchorMessage;
    } else if (anchor?.timestamp != null) {
      option.beginTime = anchor!.timestamp;
    }
    final result = await _service.getMessageList(option: option);
    final list = _unwrap(result);
    final messages = await _mapWithReactions(list);
    return ChatMessagePage(
      messages: messages,
      hasMore: messages.length >= limit,
      nextAnchor: messages.isEmpty
          ? null
          : ChatMessageAnchor(
              messageId: messages.last.id,
              timestamp: messages.last.timestamp.millisecondsSinceEpoch,
            ),
    );
  }

  /// Maps NIM messages and attaches their quick comments (快捷评论).
  ///
  /// The comments come back as a flat set of records; each one carries a
  /// `messageRefer`, so they are attributed by identity instead of trusting the
  /// map key. Requests are batched because the SDK limits how many messages a
  /// single call may carry.
  Future<List<ChatMessage>> _mapWithReactions(List<NIMMessage> messages) async {
    final mapped = messages
        .map((message) => ChatMessageMapper.fromNim(message))
        .toList(growable: false);
    if (messages.isEmpty) {
      return mapped;
    }
    try {
      final byIdentity = <String, List<NIMMessageQuickComment>>{};
      const batchSize = 20;
      for (var i = 0; i < messages.length; i += batchSize) {
        final batch = messages.sublist(
          i,
          i + batchSize > messages.length ? messages.length : i + batchSize,
        );
        final result = await _service.getQuickCommentList(messages: batch);
        if (!result.isSuccess || result.data == null) continue;
        for (final list in result.data!.values) {
          for (final comment in list ?? const <NIMMessageQuickComment>[]) {
            final identity = _referIdentity(comment.messageRefer);
            if (identity == null) continue;
            byIdentity.putIfAbsent(identity, () => []).add(comment);
          }
        }
      }
      if (byIdentity.isEmpty) {
        return mapped;
      }
      final login = await NimCore.instance.loginService.getLoginUser();
      final me = login.isSuccess ? login.data : null;
      return [
        for (var i = 0; i < mapped.length; i++)
          _attachComments(
            mapped[i],
            messages[i],
            byIdentity,
            ChatReactionEmoji.byIndex,
            me,
          ),
      ];
    } catch (_) {
      return mapped;
    }
  }

  /// `server:<id>` when the message is on the server, otherwise `client:<id>`.
  static String? _referIdentity(NIMMessageRefer? refer) {
    if (refer == null) return null;
    final serverId = refer.messageServerId;
    if (serverId != null && serverId.isNotEmpty && serverId != '-1') {
      return 'server:$serverId';
    }
    final clientId = refer.messageClientId;
    if (clientId != null && clientId.isNotEmpty) {
      return 'client:$clientId';
    }
    return null;
  }

  static String? _messageIdentity(NIMMessage message) {
    final serverId = message.messageServerId;
    if (serverId != null && serverId.isNotEmpty && serverId != '-1') {
      return 'server:$serverId';
    }
    final clientId = message.messageClientId;
    if (clientId != null && clientId.isNotEmpty) {
      return 'client:$clientId';
    }
    return null;
  }

  ChatMessage _attachComments(
    ChatMessage message,
    NIMMessage nimMessage,
    Map<String, List<NIMMessageQuickComment>> byIdentity,
    Map<int, String> emojiByIndex,
    String? me,
  ) {
    final identity = _messageIdentity(nimMessage);
    final comments = identity == null ? null : byIdentity[identity];
    if (comments == null || comments.isEmpty) {
      return message;
    }
    final grouped = <String, List<NIMMessageQuickComment>>{};
    for (final comment in comments) {
      final index = comment.index;
      final emoji = index == null ? null : emojiByIndex[index];
      if (emoji == null) continue;
      grouped.putIfAbsent(emoji, () => []).add(comment);
    }
    if (grouped.isEmpty) {
      return message;
    }
    final reactions = <ChatReaction>[
      for (final entry in grouped.entries)
        ChatReaction(
          emoji: entry.key,
          count: entry.value.length,
          reactedByMe: me != null && entry.value.any((c) => c.operatorId == me),
        ),
    ];
    return message.copyWith(reactions: reactions);
  }

  @override
  Future<ChatMessagePage> loadMore({
    required String conversationId,
    required ChatMessageAnchor anchor,
    int limit = 30,
  }) {
    return loadHistory(
      conversationId: conversationId,
      limit: limit,
      anchor: anchor,
    );
  }

  /// Read receipt settings for newly sent messages.
  ///
  /// Without `readReceiptEnabled` NIM never produces the "N members read"
  /// updates the chat bubble needs. The host can turn it off through
  /// [chatReadReceiptEnabledProvider] (the demo's "Message read receipts"
  /// switch); the domestic client has the same user-facing switch.
  NIMSendMessageParams get _sendParams => NIMSendMessageParams(
        messageConfig: NIMMessageConfig(
          readReceiptEnabled: _readReceiptEnabled(),
          unreadEnabled: true,
        ),
      );

  /// Adds the force-push list for @-mentioned members, matching the domestic
  /// client: a mentioned member is notified even when the group is muted.
  NIMSendMessageParams _paramsFor(ChatSendRequest request) {
    final params = _sendParams;
    final pushConfig = request.pushConfig;
    if (pushConfig != null) {
      params.pushConfig = NIMMessagePushConfig(
        pushContent: pushConfig.pushContent,
        forcePush: pushConfig.forcePush,
        forcePushContent: pushConfig.forcePushContent,
        forcePushAccountIds: pushConfig.forcePushAccountIds,
      );
      return params;
    }
    if (request.mentions.isEmpty) {
      return params;
    }
    final mentionsAll = request.mentions.any((mention) => mention.isAll);
    final accountIds = mentionsAll
        ? const <String?>[]
        : request.mentions
            .map<String?>((mention) => mention.accountId)
            .toSet()
            .toList(growable: false);
    params.pushConfig = NIMMessagePushConfig(
      pushContent: request.text,
      forcePush: true,
      forcePushContent: request.text,
      forcePushAccountIds: accountIds,
    );
    return params;
  }

  @override
  Future<ChatMessage> send(ChatSendRequest request) async {
    final message = await _create(request);
    _applyMentions(message, request);
    final reply = await _anchorMessage(
      request.reply == null
          ? null
          : ChatMessageAnchor(messageId: request.reply!.messageId),
    );
    final params = _paramsFor(request);
    final result = reply == null
        ? await _service.sendMessage(
            message: message,
            conversationId: request.conversationId,
            params: params,
          )
        : await _service.replyMessage(
            message: message,
            replyMessage: reply,
            params: params,
          );
    final sent = _unwrap(result);
    final value = sent.message;
    if (value == null) {
      throw const ChatException(-1, 'Empty send result');
    }
    var mapped = ChatMessageMapper.fromNim(value);
    // The send result may omit `messageConfig`; use the config this send
    // actually requested so a message sent with read receipts stays visible
    // and one sent with the switch off stays hidden.
    mapped = mapped.copyWith(readReceiptEnabled: _readReceiptEnabled());
    // The send result may not echo the extension yet; keep the mention tokens
    // so the just-sent bubble renders its chips immediately.
    if (mapped.mentions.isEmpty && request.mentions.isNotEmpty) {
      mapped = mapped.copyWith(
        mentions: ChatMentionCodec.normalize(
          request.mentions,
          mapped.text ?? '',
        ),
      );
    }
    // Keep the quote hint resolved by the composer (display name and brief) so
    // the just-sent bubble does not flash an account id while the UI loads the
    // quoted message again.
    return request.reply == null
        ? mapped
        : mapped.copyWith(reply: request.reply);
  }

  Future<NIMMessage> _create(ChatSendRequest request) async {
    switch (request.type) {
      case ChatMessageType.text:
        return _unwrap(
            await MessageCreator.createTextMessage(request.text ?? ''));
      case ChatMessageType.image:
        final attachment = _requireAttachment(request);
        final path = attachment.localPath ?? attachment.url;
        if (path == null) {
          throw const ChatException(-1, 'Image path is required');
        }
        return _unwrap(
          await MessageCreator.createImageMessage(
            path,
            attachment.fileName,
            null,
            attachment.width ?? 0,
            attachment.height ?? 0,
          ),
        );
      case ChatMessageType.audio:
        final attachment = _requireAttachment(request);
        final path = attachment.localPath ?? attachment.url;
        if (path == null) {
          throw const ChatException(-1, 'Audio path is required');
        }
        return _unwrap(
          await MessageCreator.createAudioMessage(
            path,
            attachment.fileName,
            null,
            attachment.duration ?? 0,
          ),
        );
      case ChatMessageType.video:
        final attachment = _requireAttachment(request);
        final path = attachment.localPath ?? attachment.url;
        if (path == null) {
          throw const ChatException(-1, 'Video path is required');
        }
        return _unwrap(
          await MessageCreator.createVideoMessage(
            path,
            attachment.fileName,
            null,
            attachment.duration ?? 0,
            attachment.width ?? 0,
            attachment.height ?? 0,
          ),
        );
      case ChatMessageType.file:
        final attachment = _requireAttachment(request);
        final path = attachment.localPath ?? attachment.url;
        if (path == null) {
          throw const ChatException(-1, 'File path is required');
        }
        return _unwrap(
          await MessageCreator.createFileMessage(
            path,
            attachment.fileName,
            null,
          ),
        );
      case ChatMessageType.sticker:
        final attachment = _requireAttachment(request);
        final message = _unwrap(
          await MessageCreator.createCustomMessage(
            request.text ?? '',
            attachment.raw ?? '{}',
          ),
        );
        message.subType = 1001;
        return message;
      case ChatMessageType.custom:
        final attachment = request.attachment;
        return _unwrap(
          await MessageCreator.createCustomMessage(
            request.text ?? '',
            attachment?.raw ?? '{}',
          ),
        );
      case ChatMessageType.mergedForward:
        throw const ChatException(
            -1, 'Merged forward is built by the UI layer');
      case ChatMessageType.call:
      case ChatMessageType.notification:
      case ChatMessageType.tip:
      case ChatMessageType.unknown:
        throw const ChatException(-1, 'Unsupported message type');
    }
  }

  void _applyMentions(NIMMessage message, ChatSendRequest request) {
    if (request.mentions.isEmpty ||
        message.messageType != NIMMessageType.text) {
      return;
    }
    final text = message.text ?? '';
    final extension =
        ChatMentionCodec.toServerExtension(text, request.mentions);
    if (extension != null) {
      message.serverExtension = extension;
    }
  }

  ChatAttachment _requireAttachment(ChatSendRequest request) {
    final attachment = request.attachment;
    if (attachment == null) {
      throw const ChatException(-1, 'Attachment is required');
    }
    return attachment;
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async {
    final messages = await _loadMessagesById(messageId);
    if (messages.isEmpty) {
      return null;
    }
    return ChatMessageMapper.fromNim(messages.first);
  }

  @override
  Future<void> forwardMessage(
    String messageId,
    String targetConversationId,
  ) async {
    final message = await _messageById(messageId);
    final forwarded = await MessageCreator.createForwardMessage(message);
    final value = _unwrap(forwarded);
    if (value == null) {
      throw const ChatException(-1, 'Failed to create forward message');
    }
    final result = await _service.sendMessage(
      message: value,
      conversationId: targetConversationId,
      params: _sendParams,
    );
    _unwrap(result);
  }

  @override
  Future<List<ChatMessage>> loadMergedMessages(String rawPayload) async {
    final payload = _mergedPayload(rawPayload);
    final url = payload['url'];
    if (url is! String || url.isEmpty) {
      return const [];
    }
    final md5 = payload['md5'];
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/merged_forward_${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      final result =
          await NimCore.instance.storageService.downloadFile(url, file.path);
      if (!result.isSuccess) {
        throw ChatException(
          result.code,
          result.errorDetails ?? 'Failed to download merged messages',
        );
      }
      final bytes = await file.readAsBytes();
      if (md5 is String && md5.isNotEmpty) {
        final actual = crypto.md5.convert(bytes).toString();
        if (actual != md5) {
          throw const ChatException(-1, 'Merged message checksum mismatch');
        }
      }
      final lines = utf8.decode(bytes).split('\n');
      final messages = <ChatMessage>[];
      // The first line is the domestic forward-file header.
      for (final line in lines.skip(1)) {
        if (line.trim().isEmpty) continue;
        final decoded = await _service.messageDeserialization(line);
        if (!decoded.isSuccess || decoded.data == null) continue;
        final message = decoded.data!;
        final extension = _jsonMap(message.serverExtension);
        messages.add(
          ChatMessageMapper.fromNim(
            message,
            senderName: extension?[_mergedMessageNickKey] as String?,
            senderAvatar: extension?[_mergedMessageAvatarKey] as String?,
          ),
        );
      }
      return messages;
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {
        // The downloaded cache is best effort.
      }
    }
  }

  @override
  Future<void> forwardMessages(
    List<String> messageIds,
    String targetConversationId, {
    bool merge = false,
  }) async {
    if (!merge) {
      for (final id in messageIds) {
        await forwardMessage(id, targetConversationId);
      }
      return;
    }
    final payload = await _createMergedForwardPayload(messageIds);
    final message = await MessageCreator.createCustomMessage(
      payload.title,
      jsonEncode(payload.data),
    );
    final value = _unwrap(message);
    value.subType = 1000;
    final result = await _service.sendMessage(
      message: value,
      conversationId: targetConversationId,
      params: _sendParams,
    );
    _unwrap(result);
  }

  Future<_MergedForwardPayload> _createMergedForwardPayload(
    List<String> messageIds,
  ) async {
    final messages = <NIMMessage>[];
    for (final id in messageIds) {
      messages.add(await _messageById(id));
    }
    if (messages.isEmpty) {
      throw const ChatException(-1, 'No messages to merge');
    }
    final sourceConversation = messages.first.conversationId;
    final forwardable = messages.where((message) {
      return message.conversationId == sourceConversation &&
          message.messageType != NIMMessageType.notification &&
          message.messageType != NIMMessageType.avChat &&
          message.messageType != NIMMessageType.robot;
    }).toList(growable: false);
    if (forwardable.isEmpty) {
      throw const ChatException(-1, 'No forwardable messages');
    }

    final profiles = await _loadUserProfiles(
      forwardable.map((message) => message.senderId),
    );
    final serializedMessages = <String>[];
    final abstracts = <Map<String, dynamic>>[];
    for (final message in forwardable) {
      final senderId = message.senderId ?? '';
      final profile = profiles[senderId];
      final senderName = _profileName(profile, senderId);
      final extension = message.serverExtension;
      try {
        final mergedExtension = _jsonMap(extension) ?? <String, dynamic>{};
        mergedExtension[_mergedMessageNickKey] = senderName;
        mergedExtension[_mergedMessageAvatarKey] = profile?.avatar;
        message.serverExtension = jsonEncode(mergedExtension);
        final result = await _service.messageSerialization(message);
        if (!result.isSuccess || result.data?.isNotEmpty != true) {
          continue;
        }
        serializedMessages.add(result.data!);
        if (abstracts.length < 3) {
          abstracts.add(<String, dynamic>{
            'senderNick': senderName,
            'content': _mergedMessageBrief(message),
            'userAccId': senderId,
          });
        }
      } finally {
        message.serverExtension = extension;
      }
    }
    if (serializedMessages.isEmpty) {
      throw const ChatException(-1, 'Failed to serialize merged messages');
    }
    final depth = _mergedForwardDepthOf(forwardable);
    if (depth > 3) {
      throw const ChatException(-1, 'Merged forward depth limit exceeded');
    }
    final serializedText = [
      jsonEncode(<String, dynamic>{
        'version': 0,
        'terminal': 3,
        'message_count': serializedMessages.length,
      }),
      ...serializedMessages,
    ].join('\n');

    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/merged_forward_${DateTime.now().microsecondsSinceEpoch}',
    );
    try {
      await file.writeAsString(serializedText, encoding: utf8);
      final task = await NimCore.instance.storageService.createUploadFileTask(
        NIMUploadFileParams(filePath: file.path),
      );
      if (!task.isSuccess || task.data == null) {
        throw ChatException(
          task.code,
          task.errorDetails ?? 'Failed to create merged message upload',
        );
      }
      final upload =
          await NimCore.instance.storageService.uploadFile(task.data!);
      if (!upload.isSuccess || upload.data == null || upload.data!.isEmpty) {
        throw ChatException(
          upload.code,
          upload.errorDetails ?? 'Failed to upload merged messages',
        );
      }
      final bytes = await file.readAsBytes();
      final sessionId = _conversationTargetId(sourceConversation);
      final sessionName = await _mergedForwardSessionName(
        sourceConversation,
        forwardable.first,
        sessionId,
        profiles,
      );
      return _MergedForwardPayload(
        title: forwardable.first.text ?? 'Merged messages',
        data: <String, dynamic>{
          'type': 101,
          'data': <String, dynamic>{
            'sessionId': sessionId,
            'sessionName': sessionName,
            'url': upload.data,
            'md5': crypto.md5.convert(bytes).toString(),
            'depth': depth,
            'abstracts': abstracts,
          },
        },
      );
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {
        // The temporary source file is best effort.
      }
    }
  }

  static const _mergedMessageNickKey = 'mergedMessageNickKey';
  static const _mergedMessageAvatarKey = 'mergedMessageAvatarKey';

  Future<Map<String, NIMUserInfo>> _loadUserProfiles(
    Iterable<String?> accountIds,
  ) async {
    final ids = accountIds
        .whereType<String>()
        .where((id) => id.isNotEmpty)
        .toSet()
        .toList(growable: false);
    if (ids.isEmpty) return const <String, NIMUserInfo>{};

    final profiles = <String, NIMUserInfo>{};
    try {
      final local = await NimCore.instance.userService.getUserList(ids);
      if (local.isSuccess && local.data != null) {
        for (final user in local.data!) {
          final id = user.accountId;
          if (id != null && id.isNotEmpty) profiles[id] = user;
        }
      }
    } catch (_) {
      // Metadata is best effort; the account ID remains a valid fallback.
    }
    final missing = ids.where((id) => !profiles.containsKey(id)).toList();
    if (missing.isEmpty) return profiles;
    try {
      final cloud =
          await NimCore.instance.userService.getUserListFromCloud(missing);
      if (cloud.isSuccess && cloud.data != null) {
        for (final user in cloud.data!) {
          final id = user.accountId;
          if (id != null && id.isNotEmpty) profiles[id] = user;
        }
      }
    } catch (_) {
      // Keep the local/ID fallback when profile lookup is unavailable.
    }
    return profiles;
  }

  static String _profileName(NIMUserInfo? profile, String fallback) {
    final name = profile?.name?.trim();
    return name == null || name.isEmpty ? fallback : name;
  }

  Future<String> _mergedForwardSessionName(
    String? conversationId,
    NIMMessage message,
    String fallback,
    Map<String, NIMUserInfo> profiles,
  ) async {
    final target =
        fallback.isEmpty ? _conversationTargetId(conversationId) : fallback;
    final type = message.conversationType;
    if (type == NIMConversationType.p2p) {
      final profile =
          profiles[target] ?? (await _loadUserProfiles([target]))[target];
      return _profileName(profile, target);
    }
    if (type == NIMConversationType.team ||
        type == NIMConversationType.superTeam) {
      try {
        final team = await NimCore.instance.teamService.getTeamInfo(
          target,
          type == NIMConversationType.superTeam
              ? NIMTeamType.typeSuper
              : NIMTeamType.typeNormal,
        );
        if (team.isSuccess && team.data != null && team.data!.name.isNotEmpty) {
          return team.data!.name;
        }
      } catch (_) {
        // The team ID is still a usable title when the profile is unavailable.
      }
    }
    return target;
  }

  static Map<String, dynamic>? _jsonMap(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? decoded.cast<String, dynamic>() : null;
    } catch (_) {
      return null;
    }
  }

  static Map<String, dynamic> _mergedPayload(String raw) {
    final decoded = _jsonMap(raw);
    if (decoded == null) return const <String, dynamic>{};
    final nested = decoded['data'];
    if (nested is Map) return nested.cast<String, dynamic>();
    return decoded;
  }

  static String _conversationTargetId(String? conversationId) {
    if (conversationId == null || conversationId.isEmpty) return '';
    // NIM's canonical id is `type|scope|target`; older call sites also use
    // `type:target`.  The merged-forward protocol requires the target only.
    final parts = conversationId.split(RegExp(r'[|:]'));
    if (parts.length >= 3 && parts[2].isNotEmpty) return parts[2];
    if (parts.length == 2 && parts[1].isNotEmpty) return parts[1];
    return conversationId;
  }

  static String _mergedMessageBrief(NIMMessage message) {
    final text = message.text?.trim();
    if (text != null && text.isNotEmpty) return text;
    return switch (message.messageType) {
      NIMMessageType.image => 'Image',
      NIMMessageType.audio => 'Audio',
      NIMMessageType.video => 'Video',
      NIMMessageType.file => 'File',
      NIMMessageType.call || NIMMessageType.avChat => 'Call',
      NIMMessageType.custom =>
        message.subType == 1000 ? 'Forwarded messages' : 'Custom message',
      NIMMessageType.notification => 'Notification',
      NIMMessageType.tip => 'Tip',
      _ => 'Message',
    };
  }

  static int _mergedForwardDepthOf(List<NIMMessage> messages) {
    var maxDepth = 0;
    for (final message in messages) {
      final raw = message.attachment?.raw;
      if (raw == null || raw.isEmpty) continue;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map) continue;
        final directDepth = decoded['depth'];
        final data = decoded['data'];
        final nestedDepth = data is Map ? data['depth'] : null;
        final value = directDepth is num
            ? directDepth.toInt()
            : nestedDepth is num
                ? nestedDepth.toInt()
                : 0;
        if (value > maxDepth) maxDepth = value;
      } catch (_) {
        // Keep malformed custom messages at depth zero.
      }
    }
    return maxDepth + 1;
  }

  @override
  Future<void> resend(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.sendMessage(
      message: message,
      conversationId: message.conversationId ?? '',
      params: _sendParams,
    );
    _unwrap(result);
  }

  @override
  Future<void> delete(String messageId, {bool onlyLocal = false}) async {
    final message = await _messageById(messageId);
    final result = await _service.deleteMessage(
      message: message,
      onlyDeleteLocal: onlyLocal,
    );
    _check(result);
  }

  @override
  Future<void> recall(String messageId) async {
    final message = await _messageById(messageId);
    final result = await _service.revokeMessage(message: message);
    _check(result);
  }

  @override
  Future<void> addReaction(String messageId, String emoji) async {
    final message = await _messageById(messageId);
    final index = ChatReactionEmoji.indexOf(emoji);
    if (index == null) {
      throw ArgumentError.value(emoji, 'emoji', 'Unknown reaction emoji');
    }
    final result = await _service.addQuickComment(
      message: message,
      index: index,
    );
    _check(result);
  }

  @override
  Future<void> removeReaction(String messageId, String emoji) async {
    final message = await _messageById(messageId);
    final index = ChatReactionEmoji.indexOf(emoji);
    if (index == null) {
      throw ArgumentError.value(emoji, 'emoji', 'Unknown reaction emoji');
    }
    final result = await _service.removeQuickComment(
      messageRefer: message,
      index: index,
    );
    _check(result);
  }

  @override
  Stream<ChatMessageEvent> get events => _events.stream;

  /// Releases NIM listeners and closes repository streams.
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    unawaited(_events.close());
    unawaited(_progress.close());
  }

  @override
  Stream<ChatMessageProgress> get progress => _progress.stream;

  Future<NIMMessage?> _anchorMessage(ChatMessageAnchor? anchor) async {
    if (anchor?.messageId == null) {
      return null;
    }
    final messages = await _loadMessagesById(anchor!.messageId!);
    return messages.isEmpty ? null : messages.first;
  }

  Future<NIMMessage> _messageById(String id) async {
    final messages = await _loadMessagesById(id);
    if (messages.isEmpty) {
      throw ChatException(-1, 'Message $id not found');
    }
    return messages.first;
  }

  Future<List<NIMMessage>> _loadMessagesById(String id) async {
    final local = await _service.getMessageListByIds(messageClientIds: [id]);
    if (local.isSuccess && local.data?.isNotEmpty == true) {
      return local.data!;
    }
    // Search by server ID as a fallback. Search and PIN results may expose a
    // server ID after restoring the local database or on a new device.
    final remote = await _service.getMessageListByRefers(
      messageRefers: [NIMMessageRefer(messageServerId: id)],
    );
    return _unwrap(remote);
  }

  T _unwrap<T>(NIMResult<T> result) {
    if (!result.isSuccess || result.data == null) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
    return result.data as T;
  }

  void _check(NIMResult<void> result) {
    if (!result.isSuccess) {
      throw ChatException(result.code, result.errorDetails ?? 'NIM error');
    }
  }
}
