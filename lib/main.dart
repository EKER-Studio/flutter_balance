import 'dart:ui' as ui;

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:balance/app.dart';
import 'package:balance/core/bloc/app_bloc_observer.dart';
import 'package:balance/core/config/app_environment.dart';
import 'package:balance/core/di/injection.dart';
import 'package:balance/core/utils/analytics.dart';
import 'package:balance/core/utils/crash_reporter.dart';
import 'package:balance/features/settings/presentation/bloc/app_settings_bloc.dart';
import 'package:balance/core/presentation/screens/app_initialization_error_screen.dart';
import 'package:balance/firebase_options.dart';

/// Serves as the entry point of the Balance application.
///
/// Bootstraps platform bindings, HydratedBloc storage, Firebase services, and
/// the [AppSettingsBloc] before running the app. Heavy asynchronous
/// resources (Isar, NotificationService, Health) are initialized lazily inside
/// [App] while [AppSplashScreen] remains visible.
Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Configure true edge-to-edge mode and transparent system overlays for Android 15 & modern devices.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  Bloc.observer = const AppBlocObserver();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    AppCrashReporter.setFirebaseAvailable(true);
    AppAnalytics.setFirebaseAvailable(true);
    // Privacy-by-default: collection stays off until the user opts in via
    // Settings → Privacy. Persisted preferences are applied below once the
    // AppSettingsBloc is available.
    AppCrashReporter.setCollectionEnabled(false);
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
    await AppAnalytics.setAnalyticsCollectionEnabled(false);
  } catch (error, stackTrace) {
    AppCrashReporter.setFirebaseAvailable(false);
    AppAnalytics.setFirebaseAvailable(false);
    await AppCrashReporter.recordError(
      error,
      stackTrace,
      reason: 'Firebase initialization skipped or failed',
      fatal: false,
    );
  }

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppCrashReporter.recordError(
      details.exception,
      details.stack,
      reason: 'FlutterError: ${details.context?.toDescription()}',
      fatal: true,
    );
  };

  ui.PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    AppCrashReporter.recordError(
      error,
      stack,
      reason: 'Unhandled asynchronous platform error',
      fatal: true,
    );
    return true;
  };

  try {
    final storageDirectory = HydratedStorageDirectory(
      (await getApplicationDocumentsDirectory()).path,
    );
    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: storageDirectory,
    );

    await configureDependencies(environment: AppEnvironment.current.name);

    final settingsBloc = getIt<AppSettingsBloc>();

    // Apply persisted privacy preferences (opt-in). Debug builds never
    // collect, regardless of stored preferences.
    if (!kDebugMode) {
      try {
        final prefs = settingsBloc.state;
        AppCrashReporter.setCollectionEnabled(prefs.crashReportingEnabled);
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          prefs.crashReportingEnabled,
        );
        await AppAnalytics.setAnalyticsCollectionEnabled(
          prefs.analyticsEnabled,
        );
      } catch (e, stack) {
        // Privacy flags are best-effort; startup must never fail on them, but
        // the failure must remain diagnosable.
        await AppCrashReporter.recordError(
          e,
          stack,
          reason: 'Failed to apply persisted privacy preferences',
          fatal: false,
        );
      }
    }

    runApp(
      BlocProvider<AppSettingsBloc>.value(
        value: settingsBloc,
        child: const App(),
      ),
    );
  } catch (error, stackTrace) {
    AppCrashReporter.recordError(
      error,
      stackTrace,
      reason: 'App storage initialization failed',
      fatal: true,
    );

    // Remove the splash manually when storage initialization fails.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });

    runApp(AppInitializationErrorScreen(error: error, onRetry: () => main()));
  }
}
