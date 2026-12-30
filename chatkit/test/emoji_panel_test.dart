import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('emoji panel inserts unicode and backspace removes a grapheme',
      (tester) async {
    final repo = _Repo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatMessageRepositoryProvider.overrideWithValue(repo)],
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
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(402, 874),
              padding: EdgeInsets.only(top: 62, bottom: 34),
              viewPadding: EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: ChatPage(conversationId: 'p2p:a1'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open the panel.
    await tester
        .tap(find.byKey(const ValueKey('chat-composer-chat_emoji.svg')));
    await tester.pumpAndSettle();

    // Tap the first emoji in the grid.
    await tester.tap(find.text('😀').first);
    await tester.pumpAndSettle();

    final field = find.byType(TextField);
    var controller = tester.widget<TextField>(field).controller!;
    expect(controller.text, '😀');

    // Backspace must remove the whole emoji, not one UTF-16 unit.
    controller.text = '❤️';
    controller.selection = const TextSelection.collapsed(offset: 2);
    await tester.pump();
    await tester.tap(find.byIcon(Icons.backspace_outlined));
    await tester.pumpAndSettle();
    controller = tester.widget<TextField>(field).controller!;
    expect(controller.text, isEmpty, reason: 'heart + VS16 must go together');

    // The sent payload is plain Unicode.
    await tester.tap(find.text('😀').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('chat-composer-send')));
    await tester.pumpAndSettle();
    expect(repo.sentTexts, contains('😀'));

    // Closing returns to the keyboard state.
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.backspace_outlined), findsNothing);
  });
}

class _Repo implements ChatMessageRepository {
  final sentTexts = <String>[];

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
    return const ChatMessagePage(messages: [], hasMore: false);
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
