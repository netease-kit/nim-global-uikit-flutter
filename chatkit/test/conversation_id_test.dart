import 'package:chatkit/src/conversation_id.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('conversationTargetId', () {
    test('reads the target from a NIM conversation id', () {
      expect(conversationTargetId('p2p|1|account_123'), 'account_123');
      expect(conversationTargetId('team|1|team_456'), 'team_456');
    });

    test('still accepts the colon form used by older call sites', () {
      expect(conversationTargetId('p2p:account_123'), 'account_123');
      expect(conversationTargetId('team:team_456'), 'team_456');
    });

    test('falls back to the raw id when there is nothing to split', () {
      expect(conversationTargetId('account_123'), 'account_123');
    });
  });

  group('conversationIsTeam', () {
    test('trusts the explicit conversation type', () {
      expect(conversationIsTeam('p2p|1|a', 'team'), isTrue);
      expect(conversationIsTeam('team|1|t', 'p2p'), isFalse);
    });

    test('infers from the id prefix when the type is missing', () {
      expect(conversationIsTeam('team|1|t', null), isTrue);
      expect(conversationIsTeam('superTeam|1|t', null), isTrue);
      expect(conversationIsTeam('p2p|1|a', null), isFalse);
      expect(conversationIsTeam('team:t9', null), isTrue);
    });
  });
}
