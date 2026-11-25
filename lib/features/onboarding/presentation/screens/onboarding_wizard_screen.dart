import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:balance/core/integrations/csv/csv_import_service.dart';
import 'package:balance/features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:balance/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:balance/features/onboarding/presentation/widgets/sections/onboarding_wizard_content.dart';
import 'package:balance/features/settings/presentation/bloc/app_settings_bloc.dart';

/// Container screen for the initial onboarding wizard.
///
/// Hosts the multi-step onboarding flow (extended with an optional biometric
/// step when the device supports credentials) and scopes an [OnboardingBloc]
/// to the wizard via BlocProvider. The bloc is seeded from the current
/// [AppSettingsBloc] state.
class OnboardingWizardScreen extends StatelessWidget {
  final VoidCallback? onWizardCompleted;

  /// Service used by the CSV import step; defaults to a real
  /// [CsvImportService] and can be replaced with a fake in tests.
  final CsvImportService? csvImportService;

  const OnboardingWizardScreen({
    super.key,
    this.onWizardCompleted,
    this.csvImportService,
  });

  @override
  Widget build(BuildContext context) {
    final isBiometricSupported = context.select(
      (AppSettingsBloc bloc) => bloc.state.isBiometricSupported,
    );

    return BlocProvider<OnboardingBloc>(
      create: (context) {
        final settingsState = context.read<AppSettingsBloc>().state;
        return OnboardingBloc(
          totalSteps: isBiometricSupported ? 9 : 8,
          initialUnit: settingsState.measurementUnit,
          initialTargetWeight: settingsState.targetWeight,
        )..add(const OnboardingStarted());
      },
      child: OnboardingWizardContent(
        onWizardCompleted: onWizardCompleted,
        csvImportService: csvImportService,
      ),
    );
  }
}
