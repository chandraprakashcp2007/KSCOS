import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router/app_router.dart';
import 'core/services/app_preferences_service.dart';
import 'core/services/secure_supabase_storage.dart';
import 'core/services/supabase_backend_configuration.dart';
import 'core/theme/app_theme.dart';
import 'shared/repositories/pending_order_sync.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final backendConfiguration = SupabaseBackendConfiguration.fromBuild;
  var backendStatus = SupabaseBackendStatus.fromConfiguration(
    backendConfiguration,
  );

  if (backendConfiguration.validationMessage == null) {
    try {
      final secureAuthStorage = kIsWeb
          ? null
          : SecureSupabaseStorage(
              secureStorage: const FlutterSecureStorage(),
              preferences: prefs,
              sessionKey:
                  'sb-${Uri.parse(backendConfiguration.url).host.split('.').first}-auth-token',
            );
      await Supabase.initialize(
        url: backendConfiguration.url.trim(),
        // ignore: deprecated_member_use
        anonKey: backendConfiguration.anonKey.trim(),
        authOptions: secureAuthStorage == null
            ? const FlutterAuthClientOptions()
            : FlutterAuthClientOptions(
                localStorage: secureAuthStorage,
                pkceAsyncStorage: secureAuthStorage,
              ),
      );
      backendStatus = SupabaseBackendStatus.ready;
    } catch (_) {
      // Do not log configuration values or exception text. Auth screens show
      // the same actionable diagnostic used by the app's startup status.
      backendStatus = SupabaseBackendStatus.initializationFailed;
    }
  }
  SupabaseBackendRuntime.status = backendStatus;

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        supabaseBackendStatusProvider.overrideWithValue(backendStatus),
      ],
      child: const KscosApp(),
    ),
  );
}

class KscosApp extends ConsumerWidget {
  const KscosApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(pendingOrderSyncSupervisorProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'KSCOS — KIOT Campus Super App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(ref.watch(textScaleProvider)),
            disableAnimations:
                media.disableAnimations || ref.watch(reduceMotionProvider),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
