import 'package:material_ui/material_ui.dart';
import 'package:balance/l10n/localizations.dart';

/// A presentational widget displaying a progress spinner during CSV parsing.
class CsvImportLoadingView extends StatelessWidget {
  const CsvImportLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16.0),
          Text(
            l10n.csvImportLoading,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
