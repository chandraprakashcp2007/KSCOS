import 'package:flutter_test/flutter_test.dart';
import 'package:kscos_canteen/shared/models/pickup_qr_token.dart';

void main() {
  test('recognizes secure order and counter QR token formats', () {
    final order = PickupQrToken.tryParse(List.filled(64, 'a').join());
    final counter = PickupQrToken.tryParse(
      'KSCOS-CASH-${List.filled(64, 'b').join()}',
    );

    final student = PickupQrToken.tryParse(
      'KSCOS-STUDENT-${List.filled(64, 'c').join()}',
    );

    expect(order?.kind, PickupQrTokenKind.order);
    expect(counter?.kind, PickupQrTokenKind.counterSale);
    expect(student?.kind, PickupQrTokenKind.studentClaim);
  });

  test('rejects arbitrary, truncated and malformed camera payloads', () {
    expect(PickupQrToken.tryParse('https://example.com'), isNull);
    expect(
      PickupQrToken.tryParse('KSCOS-CASH-${List.filled(32, 'a').join()}'),
      isNull,
    );
    expect(PickupQrToken.tryParse(List.filled(64, 'G').join()), isNull);
  });
}
