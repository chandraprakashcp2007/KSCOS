enum PickupQrTokenKind { order, counterSale, studentClaim }

class PickupQrToken {
  static final RegExp _orderPattern = RegExp(r'^[0-9a-f]{64}$');
  static final RegExp _counterPattern = RegExp(r'^KSCOS-CASH-[0-9a-f]{64}$');
  static final RegExp _studentClaimPattern = RegExp(
    r'^KSCOS-STUDENT-[0-9a-f]{64}$',
  );

  final String value;
  final PickupQrTokenKind kind;

  const PickupQrToken._(this.value, this.kind);

  static PickupQrToken? tryParse(String value) {
    if (_orderPattern.hasMatch(value)) {
      return PickupQrToken._(value, PickupQrTokenKind.order);
    }
    if (_counterPattern.hasMatch(value)) {
      return PickupQrToken._(value, PickupQrTokenKind.counterSale);
    }
    if (_studentClaimPattern.hasMatch(value)) {
      return PickupQrToken._(value, PickupQrTokenKind.studentClaim);
    }
    return null;
  }

  static bool isValid(String value) => tryParse(value) != null;

  static bool isStudentClaim(String value) =>
      _studentClaimPattern.hasMatch(value);
}
