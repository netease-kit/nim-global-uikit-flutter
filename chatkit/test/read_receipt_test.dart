// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:chatkit/src/avatar.dart';
import 'package:chatkit/src/chat_read_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('direct chat shows a grey check while unread', (tester) async {
    await _pump(
      tester,
      conversationId: 'p2p|1|a1',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'p2p|1|a1',
          text: 'Hello',
        ),
      ],
    );

    expect(find.byType(ChatReadStatus), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-receipt-unread')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-receipt-read')), findsNothing);
  });

  testWidgets('direct chat turns the check green once read', (tester) async {
    await _pump(
      tester,
      conversationId: 'p2p|1|a1',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'p2p|1|a1',
          text: 'Hello',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 1,
            totalCount: 1,
          ),
        ),
      ],
    );

    expect(find.byKey(const ValueKey('chat-receipt-read')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-receipt-unread')), findsNothing);

    final status = tester.widget<ChatReadStatus>(find.byType(ChatReadStatus));
    expect(status.isGroup, isFalse);
    expect(status.readCount, 1);
    expect(status.totalCount, 1);
  });

  testWidgets('group chat shows the partial ring and the full-read check',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Partial',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 1,
            totalCount: 3,
          ),
        ),
        _message(
          id: 'm2',
          conversationId: 'team|1|t1',
          text: 'All read',
          receipt: const ChatReadReceipt(
            messageId: 'm2',
            readCount: 3,
            totalCount: 3,
          ),
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
    );

    expect(
      find.byKey(const ValueKey('chat-receipt-group-partial')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('chat-receipt-read')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-receipt-group-unread')),
      findsNothing,
    );
    // Figma `23448-6537`: the mark sits in a 24pt slot flush with the bubble
    // bottom, and the group receipt uses #269244.
    final receiptBox = find.byKey(const ValueKey('chat-receipt-box'));
    expect(tester.getSize(receiptBox.first), const Size(24, 16));
    expect(ChatTheme.receiptRead, const Color(0xFF269244));
    expect(ChatTheme.p2pReceiptRead, const Color(0xFF22813A));
  });

  testWidgets('group chat with no reads shows the empty ring', (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Unread',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 0,
            totalCount: 3,
          ),
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
    );

    expect(
      find.byKey(const ValueKey('chat-receipt-group-unread')),
      findsOneWidget,
    );
    final status = tester.widget<ChatReadStatus>(find.byType(ChatReadStatus));
    expect(status.totalCount, 3);
    expect(status.onTap, isNotNull);
  });

  testWidgets('group message without a loaded receipt still shows unread',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Freshly sent',
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
    );

    expect(
      find.byKey(const ValueKey('chat-receipt-group-unread')),
      findsOneWidget,
    );
    final status = tester.widget<ChatReadStatus>(find.byType(ChatReadStatus));
    // The ring falls back to the group members (minus the sender) and stays
    // tappable while the server receipt has not arrived yet.
    expect(status.totalCount, 2);
    expect(status.onTap, isNotNull);
  });

  testWidgets('viewing a group chat reports incoming messages as read',
      (tester) async {
    final receipts = _FakeReadReceiptRepository();
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Hello',
          direction: ChatMessageDirection.incoming,
          senderId: 'a1',
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
      receipts: receipts,
    );

    expect(receipts.markedTeam, [
      ['m1'],
    ]);
  });

  testWidgets('viewing a direct chat reports the latest message as read',
      (tester) async {
    final receipts = _FakeReadReceiptRepository();
    await _pump(
      tester,
      conversationId: 'p2p|1|a1',
      messages: [
        _message(
          id: 'm2',
          conversationId: 'p2p|1|a1',
          text: 'Newest',
          direction: ChatMessageDirection.incoming,
          senderId: 'a1',
        ),
        _message(
          id: 'm1',
          conversationId: 'p2p|1|a1',
          text: 'Older',
          direction: ChatMessageDirection.incoming,
          senderId: 'a1',
        ),
      ],
      receipts: receipts,
    );

    expect(receipts.markedP2P, ['m2']);
  });

  testWidgets('group header shows the member count under the team name',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: const [],
      teamRepository: _FakeTeamRepository(
        memberCount: 12,
        name: 'User Experience Design',
      ),
    );

    expect(find.text('User Experience Design'), findsOneWidget);
    expect(find.text('12 members'), findsOneWidget);
  });

  testWidgets('group receipt is tappable only while someone is unread',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Partial',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 1,
            totalCount: 3,
          ),
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
    );

    final status = tester.widget<ChatReadStatus>(find.byType(ChatReadStatus));
    expect(status.onTap, isNotNull);
  });

  testWidgets('fully-read group receipt is not tappable', (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'All read',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 3,
            totalCount: 3,
          ),
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
    );

    final status = tester.widget<ChatReadStatus>(find.byType(ChatReadStatus));
    expect(status.onTap, isNull);
  });

  testWidgets('receipt is hidden when the message disabled read receipts',
      (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'No receipts',
          readReceiptEnabled: false,
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 1,
            totalCount: 3,
          ),
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 3),
    );

    expect(find.byType(ChatReadStatus), findsNothing);
  });

  testWidgets('large groups do not show per-message receipts', (tester) async {
    await _pump(
      tester,
      conversationId: 'team|1|t1',
      conversationType: 'team',
      messages: [
        _message(
          id: 'm1',
          conversationId: 'team|1|t1',
          text: 'Large group',
          receipt: const ChatReadReceipt(
            messageId: 'm1',
            readCount: 1,
            totalCount: 120,
          ),
        ),
      ],
      teamRepository: _FakeTeamRepository(memberCount: 120),
    );

    expect(find.byType(ChatReadStatus), findsNothing);
  });

  testWidgets('read status page lists readers and unread members',
      (tester) async {
    final receipts = _FakeReadReceiptRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatReadReceiptRepositoryProvider.overrideWithValue(receipts),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
          home: const ChatReadStatusPage(
            conversationId: 'team|1|t1',
            messageId: 'm1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Message Read Status'), findsOneWidget);
    expect(find.text('Read (1)'), findsOneWidget);
    expect(find.text('Unread (2)'), findsOneWidget);
    expect(find.byKey(const ValueKey('read-status-member-a1')), findsOneWidget);
    // Figma `24657-15729`: 17pt semibold title, equal-width underline tabs
    // inside 12pt page padding and 64pt member rows with 17pt names.
    final title = tester.widget<Text>(find.text('Message Read Status'));
    expect(title.style?.fontSize, 17);
    expect(title.style?.fontWeight, FontWeight.w600);
    final readTab = tester.widget<Text>(find.text('Read (1)'));
    final unreadTab = tester.widget<Text>(find.text('Unread (2)'));
    expect(readTab.style?.fontSize, 15);
    expect(readTab.style?.color, ChatTheme.incomingText);
    expect(unreadTab.style?.color, ChatTheme.headerSubtitle);
    final readTabBox = find.byKey(const ValueKey('read-status-tab-read'));
    final unreadTabBox = find.byKey(const ValueKey('read-status-tab-unread'));
    expect(
        tester.getSize(readTabBox).width, tester.getSize(unreadTabBox).width);
    expect(tester.getTopLeft(readTabBox).dx, 12);
    final memberRow = find.byKey(const ValueKey('read-status-member-a1'));
    expect(tester.getSize(memberRow).height, 64);
    // 12pt row padding + 40pt avatar + 12pt gap before the name.
    expect(tester.getTopLeft(find.byType(ChatAvatar)).dx, 12);
    final memberNameFinder = find.descendant(
      of: memberRow,
      matching: find.byWidgetPredicate(
        (widget) => widget is Text && widget.style?.fontSize == 17,
      ),
    );
    expect(tester.getTopLeft(memberNameFinder).dx, 64);
    final memberName = tester.widget<Text>(memberNameFinder);
    expect(memberName.style?.fontSize, 17);
    expect(memberName.style?.color, ChatTheme.incomingText);

    await tester.tap(find.byKey(const ValueKey('read-status-tab-unread')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('read-status-member-a2')), findsOneWidget);
    expect(find.byKey(const ValueKey('read-status-member-a3')), findsOneWidget);
    expect(find.byKey(const ValueKey('read-status-member-a1')), findsNothing);
  });

  testWidgets('read status page shows an empty state for no readers',
      (tester) async {
    final receipts = _FakeReadReceiptRepository()
      ..detail = const ChatTeamMessageReceiptDetail(
        messageId: 'm1',
        readAccountIds: [],
        unreadAccountIds: ['a1', 'a2'],
        readCount: 0,
        unreadCount: 2,
      );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatReadReceiptRepositoryProvider.overrideWithValue(receipts),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
          home: const ChatReadStatusPage(
            conversationId: 'team|1|t1',
            messageId: 'm1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('read-status-empty')), findsOneWidget);
    expect(find.text('All unread'), findsOneWidget);
  });
}

ChatMessage _message({
  required String id,
  required String conversationId,
  required String text,
  ChatMessageDirection direction = ChatMessageDirection.outgoing,
  String senderId = 'me',
  ChatReadReceipt? receipt,
  bool readReceiptEnabled = true,
  DateTime? timestamp,
}) {
  return ChatMessage(
    id: id,
    conversationId: conversationId,
    type: ChatMessageType.text,
    direction: direction,
    status: ChatMessageStatus.sent,
    senderId: senderId,
    text: text,
    receipt: receipt,
    readReceiptEnabled: readReceiptEnabled,
    timestamp: timestamp ?? DateTime(2026, 1, 1, 0, 1),
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required String conversationId,
  String? conversationType,
  required List<ChatMessage> messages,
  _FakeTeamRepository? teamRepository,
  ChatReadReceiptRepository? receipts,
}) async {
  tester.view.physicalSize = const Size(1206, 2622);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        chatMessageRepositoryProvider.overrideWithValue(
          _FakeMessageRepository(messages: messages),
        ),
        if (teamRepository != null)
          teamRepositoryProvider.overrideWithValue(teamRepository),
        if (receipts != null)
          chatReadReceiptRepositoryProvider.overrideWithValue(receipts),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          ChatKitLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: ChatKitLocalizations.supportedLocales,
        home: ChatPage(
          conversationId: conversationId,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _FakeMessageRepository implements ChatMessageRepository {
  _FakeMessageRepository({required this.messages});

  final List<ChatMessage> messages;

  @override
  Stream<ChatMessageEvent> get events => const Stream.empty();

  @override
  Stream<ChatMessageProgress> get progress => const Stream.empty();

  @override
  Future<ChatMessagePage> loadHistory({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return ChatMessagePage(messages: messages, hasMore: false);
  }

  @override
  Future<ChatMessagePage> loadMore({
    required String conversationId,
    required ChatMessageAnchor anchor,
    int limit = 30,
  }) async {
    return const ChatMessagePage(messages: [], hasMore: false);
  }

  @override
  Future<ChatMessage> send(ChatSendRequest request) async {
    return ChatMessage(
      id: 'sent',
      conversationId: request.conversationId,
      type: request.type,
      direction: ChatMessageDirection.outgoing,
      status: ChatMessageStatus.sent,
      senderId: 'me',
      text: request.text,
      timestamp: DateTime(2026),
    );
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async => null;

  @override
  Future<void> forwardMessage(
    String messageId,
    String targetConversationId,
  ) async {}

  @override
  Future<void> forwardMessages(
    List<String> messageIds,
    String targetConversationId, {
    bool merge = false,
  }) async {}

  @override
  Future<void> resend(String messageId) async {}

  @override
  Future<void> delete(String messageId, {bool onlyLocal = false}) async {}

  @override
  Future<void> recall(String messageId) async {}

  @override
  Future<void> addReaction(String messageId, String emoji) async {}

  @override
  Future<void> removeReaction(String messageId, String emoji) async {}
}

class _FakeTeamRepository implements TeamRepository {
  _FakeTeamRepository({required this.memberCount, this.name = 'Team'});

  final int memberCount;
  final String name;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<TeamProfile> loadTeamProfile(String teamId) async {
    return TeamProfile(
      teamId: teamId,
      name: name,
      avatarUrl: null,
      intro: '',
      ownerAccountId: 'a1',
      memberCount: memberCount,
      isValid: true,
      isJoined: true,
    );
  }

  @override
  Future<List<TeamSummary>> loadJoinedTeams() async => const [];

  @override
  Future<TeamProfile?> searchTeam(String teamId) async => null;

  @override
  Future<TeamJoinOutcome> applyJoinTeam(String teamId) async =>
      TeamJoinOutcome.requested;
}

class _FakeReadReceiptRepository
    implements
        ChatReadReceiptRepository,
        ChatTeamMessageReceiptDetailRepository {
  final markedTeam = <List<String>>[];
  final markedP2P = <String>[];
  ChatTeamMessageReceiptDetail detail = const ChatTeamMessageReceiptDetail(
    messageId: 'm1',
    readAccountIds: ['a1'],
    unreadAccountIds: ['a2', 'a3'],
    readCount: 1,
    unreadCount: 2,
  );

  @override
  Stream<ChatReadReceipt> get changes => const Stream.empty();

  @override
  Stream<ChatP2PReadReceipt> get p2pChanges => const Stream.empty();

  @override
  Future<ChatReadReceipt> p2pReceipt(String messageId) async {
    return ChatReadReceipt(messageId: messageId, readCount: 0, totalCount: 1);
  }

  @override
  Future<ChatReadReceipt> teamReceipt(String messageId) async {
    return ChatReadReceipt(messageId: messageId, readCount: 0, totalCount: 3);
  }

  @override
  Future<ChatTeamMessageReceiptDetail> teamReceiptDetail(
    String messageId,
  ) async {
    return detail;
  }

  @override
  Future<int?> p2pReadTimestamp(String conversationId) async => null;

  @override
  Future<void> markP2PRead(String messageId) async {
    markedP2P.add(messageId);
  }

  @override
  Future<void> markTeamRead(List<String> messageIds) async {
    markedTeam.add(List<String>.of(messageIds));
  }
}
