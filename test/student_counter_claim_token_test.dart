import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/student_counter_claim_token.dart';

void main() {
  test('accepts a correctly formed short-lived claim token', () {
    final token = StudentCounterClaimToken.fromRpcResponse({
      'token': 'KSCOS-STUDENT-${'a' * 64}',
      'expires_at': '2026-12-01T10:02:00Z',
    });
    expect(token.isValidAt(DateTime.parse('2026-12-01T10:01:00Z')), isTrue);
    expect(token.isValidAt(DateTime.parse('2026-12-01T10:03:00Z')), isFalse);
  });

  test('rejects malformed or incomplete server token responses', () {
    expect(
      () => StudentCounterClaimToken.fromRpcResponse({
        'token': 'KSCOS-STUDENT-not-a-secret',
        'expires_at': '2026-12-01T10:02:00Z',
      }),
      throwsFormatException,
    );
    expect(
      () => StudentCounterClaimToken.fromRpcResponse({
        'token': 'KSCOS-STUDENT-${'b' * 64}',
      }),
      throwsFormatException,
    );
  });
}
