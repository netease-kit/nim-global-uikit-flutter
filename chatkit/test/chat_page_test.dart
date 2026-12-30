// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:chatkit/src/audio_glyph.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

void main() {
  testWidgets('renders messages and sends text', (tester) async {
    final repository = _FakeMessageRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('a1'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Hi');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-composer-send')));
    await tester.pumpAndSettle();

    expect(repository.sentTexts, contains('Hi'));
  });

  testWidgets('a conversation shorter than the viewport starts at the top',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final screenHeight =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(
      tester.getSize(find.byType(ListView)).height,
      lessThan(screenHeight),
    );
    expect(
      tester.getTopLeft(find.text('Hello')).dy,
      lessThan(screenHeight / 2),
    );
  });

  testWidgets('direct chat header shows and invokes the call entries',
      (tester) async {
    final call = _FakeCallCapability();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
          chatCallCapabilityProvider.overrideWithValue(call),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('chat-header-more')), findsNothing);
    expect(
        find.byKey(const ValueKey('chat-header-audio-call')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('chat-header-video-call')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chat-header-audio-call')));
    await tester.pumpAndSettle();
    expect(call.voiceCalls, 1);

    await tester.tap(find.byKey(const ValueKey('chat-header-video-call')));
    await tester.pumpAndSettle();
    expect(call.videoCalls, 1);
  });

  testWidgets('more button opens the inline panel and turns into a close icon',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('chat-composer-chat_add.svg')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-more-album')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-more-file')), findsOneWidget);
    expect(find.text('Album'), findsOneWidget);
    expect(find.text('File'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-composer-chat_more_close.svg')),
      findsOneWidget,
    );
    expect(
        find.byKey(const ValueKey('chat-composer-chat_add.svg')), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('chat-composer-chat_more_close.svg')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-more-album')), findsNothing);
    expect(find.byKey(const ValueKey('chat-composer-chat_add.svg')),
        findsOneWidget);
  });

  testWidgets('opening the more panel pushes the message list up',
      (tester) async {
    final messages = List<ChatMessage>.generate(
      20,
      (index) => ChatMessage(
        id: 'm$index',
        conversationId: 'p2p:a1',
        type: ChatMessageType.text,
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: 'a1',
        senderName: 'Alice',
        text: 'Row $index',
        timestamp: DateTime(2026, 1, 1, 0, index),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(messages: messages),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final before = tester.getRect(find.text('Row 0'));
    await tester.tap(find.byKey(const ValueKey('chat-composer-chat_add.svg')));
    await tester.pumpAndSettle();

    final after = tester.getRect(find.text('Row 0'));
    final panel = tester.getRect(find.byKey(const ValueKey('chat-more-album')));
    expect(after.top, lessThan(before.top));
    expect(after.bottom, lessThanOrEqualTo(panel.top));
  });

  testWidgets('camera entry offers photo and video capture', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('chat-composer-chat_camera.svg')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-camera-photo')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-camera-video')), findsOneWidget);
    expect(find.text('Take Photo'), findsOneWidget);
    expect(find.text('Record Video'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chat-camera-cancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-camera-video')), findsNothing);
  });

  testWidgets('album tile uses the gallery picker', (tester) async {
    final previous = ImagePickerPlatform.instance;
    final gallery = _FakeGalleryPlatform();
    ImagePickerPlatform.instance = gallery;
    addTearDown(() => ImagePickerPlatform.instance = previous);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('chat-composer-chat_add.svg')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-more-album')));
    await tester.pumpAndSettle();
    expect(gallery.mediaRequests, 1);
  });

  testWidgets('pinned message shows the operator below the bubble',
      (tester) async {
    final message = ChatMessage(
      id: 'm1',
      conversationId: 'p2p:a1',
      type: ChatMessageType.text,
      direction: ChatMessageDirection.incoming,
      status: ChatMessageStatus.sent,
      senderId: 'a1',
      senderName: 'Alice',
      text: 'Pinned hello',
      timestamp: DateTime(2026),
      pinned: true,
      pinnedBy: 'a1',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(messages: [message]),
          ),
          pinRepositoryProvider.overrideWithValue(
            _FakePinRepository([message]),
          ),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice Marked'), findsOneWidget);
  });

  testWidgets('group message long press exposes Mark in the More card',
      (tester) async {
    final message = ChatMessage(
      id: 'm1',
      conversationId: 'team|1|t1',
      type: ChatMessageType.text,
      direction: ChatMessageDirection.incoming,
      status: ChatMessageStatus.sent,
      senderId: 'a1',
      senderName: 'Alice',
      text: 'Hello',
      timestamp: DateTime(2026),
    );
    final pinRepository = _FakePinRepository([]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(messages: [message]),
          ),
          pinRepositoryProvider.overrideWithValue(pinRepository),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
          chatTeamMemberRepositoryProvider
              .overrideWithValue(_FakeTeamMemberRepository()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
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
          home: const ChatPage(
            conversationId: 'team|1|t1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();

    expect(find.text('Mark'), findsOneWidget);
    await tester.tap(find.text('Mark'));
    await tester.pumpAndSettle();

    expect(pinRepository.pinnedIds, ['m1']);
  });

  testWidgets('typing @ opens the picker and inserts a mention',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
          chatTeamMemberRepositoryProvider.overrideWithValue(
            _FakeTeamMemberRepository(),
          ),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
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
          home: const ChatPage(
            conversationId: 'team:1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The Figma composer has no @ button: the picker opens from the keyboard.
    expect(find.byIcon(Icons.alternate_email), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('chat-composer-input')),
      '@',
    );
    await tester.pumpAndSettle();

    expect(find.text('All Member'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-mention-a1')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-mention-a2')), findsOneWidget);

    // The sheet search filters the roster.
    await tester.enterText(
      find.byKey(const ValueKey('chat-mention-search')),
      'bel',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-mention-a2')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-mention-a1')), findsNothing);
    expect(find.byKey(const ValueKey('chat-mention-all')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('chat-mention-search')),
      'ali',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat-mention-a1')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('chat-mention-a1')));
    await tester.pumpAndSettle();

    final controller = tester
        .widget<TextField>(find.byKey(const ValueKey('chat-composer-input')))
        .controller!;
    expect(controller.text, '@Alice ');
    expect(controller.selection.baseOffset, '@Alice '.length);
  });

  testWidgets('sends the mention payload with the message', (tester) async {
    final repository = _FakeMessageRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
          chatTeamMemberRepositoryProvider.overrideWithValue(
            _FakeTeamMemberRepository(),
          ),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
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
          home: const ChatPage(
            conversationId: 'team:1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('chat-composer-input')),
      '@',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alice').last);
    await tester.pumpAndSettle();
    final input = tester
        .widget<TextField>(find.byKey(const ValueKey('chat-composer-input')))
        .controller!;
    input.value = const TextEditingValue(
      text: '@Alice hello',
      selection: TextSelection.collapsed(offset: 12),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-composer-send')));
    await tester.pumpAndSettle();

    expect(repository.sentMentions, hasLength(1));
    expect(repository.sentMentions.single.accountId, 'a1');
    expect(repository.sentMentions.single.start, 0);
  });

  testWidgets('selecting All Member sends an ait_all mention', (tester) async {
    final repository = _FakeMessageRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
          chatTeamMemberRepositoryProvider.overrideWithValue(
            _FakeTeamMemberRepository(),
          ),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
          currentAccountIdProvider.overrideWith((ref) => 'me'),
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
          home: const ChatPage(
            conversationId: 'team:1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('chat-composer-input')),
      '@',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-mention-all')));
    await tester.pumpAndSettle();

    final controller = tester
        .widget<TextField>(find.byKey(const ValueKey('chat-composer-input')))
        .controller!;
    expect(controller.text, '@All Member ');

    await tester.tap(find.byKey(const ValueKey('chat-composer-send')));
    await tester.pumpAndSettle();

    expect(repository.sentMentions, hasLength(1));
    expect(repository.sentMentions.single.accountId, 'ait_all');
    expect(repository.sentMentions.single.isAll, isTrue);
    expect(repository.sentTexts.single, '@All Member');
  });

  testWidgets('selects a message and exits selection mode', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Hello'));
    await tester.pumpAndSettle();
    // Select now lives in the "More" card of the Figma long-press surface.
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();

    expect(find.text('Selected 1'), findsWidgets);
    expect(find.byKey(const ValueKey('chat-select-m1')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-selection-toolbar')),
      findsOneWidget,
    );
    expect(
        find.byKey(const ValueKey('chat-selection-forward')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-selection-merge-forward')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('chat-selection-delete')), findsOneWidget);
    // Figma replaces the close action with the circular back button.
    expect(find.byIcon(Icons.close), findsNothing);

    // The circular selector toggles the message and exits when none remain.
    await tester.tap(find.byKey(const ValueKey('chat-select-m1')));
    await tester.pumpAndSettle();
    expect(find.text('a1'), findsOneWidget);

    await tester.longPress(find.text('Hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    expect(find.text('Selected 1'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('chat-header-back')));
    await tester.pumpAndSettle();
    expect(find.text('a1'), findsOneWidget);
    expect(find.text('Selected 1'), findsNothing);
  });

  testWidgets('marks the conversation read on enter and leave', (tester) async {
    final conversations = _FakeConversationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(),
          ),
          conversationRepositoryProvider.overrideWithValue(conversations),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(conversations.entered, ['p2p:a1']);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();

    expect(conversations.left, ['p2p:a1']);
  });

  testWidgets('voice bubble width grows with duration', (tester) async {
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'a1',
          conversationId: 'p2p:a1',
          type: ChatMessageType.audio,
          direction: ChatMessageDirection.incoming,
          status: ChatMessageStatus.sent,
          senderId: 'a1',
          attachment: const ChatAttachment(duration: 2000),
          timestamp: DateTime(2026, 1, 1, 0, 0),
        ),
        ChatMessage(
          id: 'a2',
          conversationId: 'p2p:a1',
          type: ChatMessageType.audio,
          direction: ChatMessageDirection.incoming,
          status: ChatMessageStatus.sent,
          senderId: 'a1',
          attachment: const ChatAttachment(duration: 20000),
          timestamp: DateTime(2026, 1, 1, 0, 1),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final waveforms = find.byType(AudioWaveform);
    expect(waveforms, findsNWidgets(2));
    final first = tester.getSize(waveforms.at(0)).width;
    final second = tester.getSize(waveforms.at(1)).width;
    expect((first - second).abs(), greaterThan(80));
  });

  testWidgets('reply quote shows sender name and quoted content',
      (tester) async {
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'm1',
          conversationId: 'p2p:a1',
          type: ChatMessageType.text,
          direction: ChatMessageDirection.outgoing,
          status: ChatMessageStatus.sent,
          senderId: 'me',
          text: 'My reply',
          timestamp: DateTime(2026, 1, 1, 0, 1),
          reply: const ChatReplyInfo(messageId: 'm0', senderId: 'a1'),
        ),
      ],
      quoted: ChatMessage(
        id: 'm0',
        conversationId: 'p2p:a1',
        type: ChatMessageType.text,
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: 'a1',
        senderName: 'Alice',
        text: 'Original message',
        timestamp: DateTime(2026),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice:'), findsOneWidget);
    expect(find.text('Original message'), findsOneWidget);
  });

  testWidgets('reply bar resolves the group sender name', (tester) async {
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'm1',
          conversationId: 'team:1',
          type: ChatMessageType.text,
          direction: ChatMessageDirection.incoming,
          status: ChatMessageStatus.sent,
          senderId: 'a1',
          text: 'Hello',
          timestamp: DateTime(2026),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
          chatTeamMemberRepositoryProvider
              .overrideWithValue(_FakeTeamMemberRepository()),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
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
          home: const ChatPage(
            conversationId: 'team:1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();

    expect(find.text('Replying to Alice'), findsOneWidget);
    final replyLabel = tester.widget<Text>(find.text('Replying to Alice'));
    expect(replyLabel.style?.fontSize, 12);
    // The reply preview shares the composer's glass surface instead of
    // floating transparently over the message list.
    expect(
      find.ancestor(
        of: find.text('Replying to Alice'),
        matching: find.byType(BackdropFilter),
      ),
      findsWidgets,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('chat-reply-bar'))).height,
      40,
    );
  });

  testWidgets('reply bar grows with the system text scale', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.125;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'm1',
          conversationId: 'team:1',
          type: ChatMessageType.text,
          direction: ChatMessageDirection.incoming,
          status: ChatMessageStatus.sent,
          senderId: 'a1',
          text: 'Hello',
          timestamp: DateTime(2026),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
          chatTeamMemberRepositoryProvider
              .overrideWithValue(_FakeTeamMemberRepository()),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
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
          home: const ChatPage(
            conversationId: 'team:1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Hello'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reply'));
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('chat-reply-bar'))).height,
      44,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('reply quote resolves a group nickname', (tester) async {
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'm1',
          conversationId: 'team:1',
          type: ChatMessageType.text,
          direction: ChatMessageDirection.outgoing,
          status: ChatMessageStatus.sent,
          senderId: 'me',
          text: 'My reply',
          timestamp: DateTime(2026, 1, 1, 0, 1),
          reply: const ChatReplyInfo(messageId: 'm0', senderId: 'a1'),
        ),
      ],
      quoted: ChatMessage(
        id: 'm0',
        conversationId: 'team:1',
        type: ChatMessageType.text,
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: 'a1',
        text: 'Original message',
        timestamp: DateTime(2026),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
          chatTeamMemberRepositoryProvider
              .overrideWithValue(_FakeTeamMemberRepository()),
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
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
          home: const ChatPage(
            conversationId: 'team:1',
            conversationType: 'team',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice:'), findsOneWidget);
    expect(find.text('Original message'), findsOneWidget);
  });

  testWidgets('reply quote shows an image thumbnail', (tester) async {
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'm1',
          conversationId: 'p2p:a1',
          type: ChatMessageType.text,
          direction: ChatMessageDirection.outgoing,
          status: ChatMessageStatus.sent,
          senderId: 'me',
          text: 'Nice picture',
          timestamp: DateTime(2026, 1, 1, 0, 1),
          reply: const ChatReplyInfo(messageId: 'm0', senderId: 'a1'),
        ),
      ],
      quoted: ChatMessage(
        id: 'm0',
        conversationId: 'p2p:a1',
        type: ChatMessageType.image,
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: 'a1',
        senderName: 'Alice',
        attachment: const ChatAttachment(url: 'https://example.com/a.png'),
        timestamp: DateTime(2026),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice:'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-reply-image-thumbnail')),
      findsOneWidget,
    );
    expect(find.text('Image'), findsNothing);
    expect(
      tester.getSize(
        find.byKey(const ValueKey('chat-reply-image-thumbnail')),
      ),
      const Size(32, 32),
    );
  });

  testWidgets('reply quote shows a video thumbnail with a play glyph',
      (tester) async {
    final repository = _FakeMessageRepository(
      messages: [
        ChatMessage(
          id: 'm1',
          conversationId: 'p2p:a1',
          type: ChatMessageType.text,
          direction: ChatMessageDirection.outgoing,
          status: ChatMessageStatus.sent,
          senderId: 'me',
          text: 'Nice video',
          timestamp: DateTime(2026, 1, 1, 0, 1),
          reply: const ChatReplyInfo(messageId: 'm0', senderId: 'a1'),
        ),
      ],
      quoted: ChatMessage(
        id: 'm0',
        conversationId: 'p2p:a1',
        type: ChatMessageType.video,
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: 'a1',
        senderName: 'Alice',
        attachment: const ChatAttachment(url: 'https://example.com/v.mp4'),
        timestamp: DateTime(2026),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(repository),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alice:'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('chat-reply-video-thumbnail')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('chat-reply-video-play')),
      findsOneWidget,
    );
    expect(find.text('Video'), findsNothing);
  });

  testWidgets('sending a message scrolls the list to the latest message',
      (tester) async {
    final messages = List<ChatMessage>.generate(
      20,
      (index) => ChatMessage(
        id: 'm$index',
        conversationId: 'p2p:a1',
        type: ChatMessageType.text,
        direction: ChatMessageDirection.incoming,
        status: ChatMessageStatus.sent,
        senderId: 'a1',
        senderName: 'Alice',
        text: 'Row $index',
        timestamp: DateTime(2025, 1, 1, 0, index),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository(messages: messages),
          ),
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
          home: const ChatPage(conversationId: 'p2p:a1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final controller =
        tester.widget<ListView>(find.byType(ListView)).controller!;
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(controller.offset, greaterThan(0));

    await tester.enterText(find.byType(TextField), 'New message');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-composer-send')));
    await tester.pumpAndSettle();

    expect(controller.offset, 0);
  });
}

class _FakeGalleryPlatform extends ImagePickerPlatform {
  int mediaRequests = 0;

  @override
  Future<List<XFile>> getMedia({required MediaOptions options}) async {
    mediaRequests++;
    return <XFile>[];
  }
}

class _FakeMessageRepository implements ChatMessageRepository {
  _FakeMessageRepository({this.messages, this.quoted});

  final List<ChatMessage>? messages;
  final ChatMessage? quoted;
  final sentTexts = <String>[];
  final sentMentions = <ChatMessageMention>[];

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
    return ChatMessagePage(
      messages: messages ??
          [
            ChatMessage(
              id: 'm1',
              conversationId: conversationId,
              type: ChatMessageType.text,
              direction: ChatMessageDirection.incoming,
              status: ChatMessageStatus.sent,
              senderId: 'a1',
              senderName: 'Alice',
              text: 'Hello',
              timestamp: DateTime(2026),
            ),
          ],
      hasMore: false,
    );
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
    sentTexts.add(request.text ?? '');
    sentMentions
      ..clear()
      ..addAll(request.mentions);
    return ChatMessage(
      id: 'm2',
      conversationId: request.conversationId,
      type: request.type,
      direction: ChatMessageDirection.outgoing,
      status: ChatMessageStatus.sent,
      senderId: 'me',
      text: request.text,
      mentions: request.mentions,
      timestamp: DateTime(2026, 1, 1, 0, 1),
    );
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async {
    return quoted?.id == messageId ? quoted : null;
  }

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

class _FakeConversationRepository implements ConversationRepository {
  final entered = <String>[];
  final left = <String>[];

  @override
  Stream<ConversationChange> get changes => const Stream.empty();

  @override
  Stream<int> get totalUnreadChanges => const Stream.empty();

  @override
  Future<ConversationPageResult> loadPage({
    required int offset,
    required int limit,
  }) async {
    return const ConversationPageResult(items: [], offset: 0, finished: true);
  }

  @override
  Future<int> loadTotalUnread() async => 0;

  @override
  Future<void> enterConversation(String conversationId) async {
    entered.add(conversationId);
  }

  @override
  Future<void> leaveConversation(String conversationId) async {
    left.add(conversationId);
  }

  @override
  Future<void> setPinned(String conversationId, bool pinned) async {}

  @override
  Future<ConversationSummary?> loadConversation(String conversationId) async {
    return null;
  }

  @override
  Future<bool> isMuted(String conversationId) async => false;

  @override
  Future<void> setMuted(
    String conversationId,
    bool muted, {
    ConversationKind? kind,
  }) async {}

  @override
  Future<void> delete(
    String conversationId, {
    required bool clearMessages,
  }) async {}
}

class _FakeCallCapability implements ChatCallCapability {
  int voiceCalls = 0;
  int videoCalls = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<void> startVideoCall(String conversationId) async {
    videoCalls++;
  }

  @override
  Future<void> startVoiceCall(String conversationId) async {
    voiceCalls++;
  }
}

class _FakePinRepository implements PinRepository {
  _FakePinRepository(this.messages);

  final List<ChatMessage> messages;
  final pinnedIds = <String>[];

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Stream<PinChange> get detailedChanges => const Stream.empty();

  @override
  Future<List<ChatMessage>> loadPinnedMessages(String conversationId) async {
    return messages;
  }

  @override
  Future<void> pin(String messageId) async {
    pinnedIds.add(messageId);
  }

  @override
  Future<void> unpin(String messageId) async {}
}

class _FakeFriendRepository implements FriendRepository {
  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    return FriendProfile(
      accountId: accountId,
      alias: null,
      name: 'Alice',
      avatarUrl: null,
      birthday: null,
      mobile: null,
      email: null,
      signature: null,
      isFriend: true,
      isBlocked: false,
    );
  }

  @override
  Future<List<FriendSummary>> loadFriends() async => const [];

  @override
  Future<void> updateAlias(String accountId, String alias) async {}

  @override
  Future<void> setBlocked(String accountId, bool blocked) async {}

  @override
  Future<void> deleteFriend(String accountId) async {}

  @override
  Future<void> addFriend(String accountId, {String? postscript}) async {}
}

class _FakeTeamMemberRepository implements ChatTeamMemberRepository {
  @override
  Future<List<ChatTeamMember>> loadMembers(String teamId) async {
    return const [
      ChatTeamMember(accountId: 'a1', name: 'Alice'),
      ChatTeamMember(accountId: 'a2', name: 'Bella'),
      ChatTeamMember(accountId: 'a3', name: 'Bob'),
    ];
  }

  @override
  Future<ChatTeamMember?> loadMember(String teamId, String accountId) async {
    return accountId == 'a1'
        ? const ChatTeamMember(accountId: 'a1', name: 'Alice')
        : null;
  }

  @override
  Future<ChatTeamRole> loadMyRole(String teamId, String accountId) async {
    return ChatTeamRole.member;
  }

  @override
  Future<bool> canMentionAll(String teamId, String? accountId) async => true;
}
