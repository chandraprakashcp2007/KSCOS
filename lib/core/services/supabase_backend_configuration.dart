import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Validates the public Supabase settings injected into a Flutter build.
///
/// These values identify the project and client key; privileged service-role
/// credentials must never be added here.
class SupabaseBackendConfiguration {
  const SupabaseBackendConfiguration({
    required this.url,
    required this.anonKey,
  });

  final String url;
  final String anonKey;

  static const fromBuild = SupabaseBackendConfiguration(
    url: String.fromEnvironment('SUPABASE_URL'),
    anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  String? get validationMessage {
    final trimmedUrl = url.trim();
    final trimmedKey = anonKey.trim();
    if (trimmedUrl.isEmpty && trimmedKey.isEmpty) {
      return 'Supabase is not configured for this app build. Add SUPABASE_URL and SUPABASE_ANON_KEY to the Flutter run configuration.';
    }
    if (trimmedUrl.isEmpty) {
      return 'SUPABASE_URL is missing from the Flutter run configuration.';
    }
    if (trimmedKey.isEmpty) {
      return 'SUPABASE_ANON_KEY is missing from the Flutter run configuration.';
    }
    final parsed = Uri.tryParse(trimmedUrl);
    if (parsed == null || !parsed.hasAuthority || parsed.host.isEmpty) {
      return 'SUPABASE_URL is not a valid project URL.';
    }
    final isLocal =
        parsed.host == 'localhost' ||
        parsed.host == '127.0.0.1' ||
        parsed.host == '10.0.2.2';
    if (parsed.scheme != 'https' && !(isLocal && parsed.scheme == 'http')) {
      return 'SUPABASE_URL must use HTTPS. HTTP is allowed only for a local test server.';
    }
    if (trimmedKey.length < 20) {
      return 'SUPABASE_ANON_KEY does not look like a valid public client key.';
    }
    return null;
  }
}

class SupabaseBackendStatus {
  const SupabaseBackendStatus._({required this.isReady, required this.message});

  final bool isReady;
  final String message;

  factory SupabaseBackendStatus.fromConfiguration(
    SupabaseBackendConfiguration configuration,
  ) {
    final issue = configuration.validationMessage;
    return SupabaseBackendStatus._(
      isReady: false,
      message: issue ?? 'Supabase initialization has not completed.',
    );
  }

  static const ready = SupabaseBackendStatus._(
    isReady: true,
    message: 'Supabase is initialized.',
  );

  static const initializationFailed = SupabaseBackendStatus._(
    isReady: false,
    message: 'Supabase could not initialize. Check that the project is active, the project URL is correct, and the public anon/publishable key is current.',
  );
}

/// Set once during app startup; auth must not infer readiness from a partially
/// initialized Supabase singleton.
final supabaseBackendStatusProvider = Provider<SupabaseBackendStatus>(
  (ref) => SupabaseBackendRuntime.status,
);

class SupabaseBackendRuntime {
  SupabaseBackendRuntime._();

  static SupabaseBackendStatus status = SupabaseBackendStatus.fromConfiguration(
    SupabaseBackendConfiguration.fromBuild,
  );
}
