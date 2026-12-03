class StudentCounterClaimToken {
  final String token;
  final DateTime expiresAt;

  const StudentCounterClaimToken({
    required this.token,
    required this.expiresAt,
  });

  factory StudentCounterClaimToken.fromRpcResponse(Object? response) {
    if (response is! Map) {
      throw const FormatException(
        'The service returned an invalid student token.',
      );
    }
    final token = response['token'];
    final rawExpiry = response['expires_at'];
    final expiry = rawExpiry is String ? DateTime.tryParse(rawExpiry) : null;
    if (token is! String ||
        !RegExp(r'^KSCOS-STUDENT-[0-9a-f]{64}$').hasMatch(token) ||
        expiry == null) {
      throw const FormatException(
        'The service returned an invalid student token.',
      );
    }
    return StudentCounterClaimToken(token: token, expiresAt: expiry.toLocal());
  }

  bool isValidAt(DateTime now) => expiresAt.isAfter(now);
}
