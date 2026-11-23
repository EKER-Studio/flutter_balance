import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:balance/core/models/measurement_unit.dart';
import 'package:balance/features/dashboard/presentation/widgets/components/weight_delta_chip.dart';
import 'package:balance/features/weight/domain/entities/weight_entry.dart';
import 'package:balance/l10n/app_localizations.dart';

void main() {
  Widget buildSubject({VoidCallback? onTap}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: Center(
          child: WeightDeltaChip(
            entries: [
              WeightEntry(
                id: 1,
                weightKg: 80.0,
                dateTime: DateTime(2026, 1, 1),
              ),
              WeightEntry(
                id: 2,
                weightKg: 78.0,
                dateTime: DateTime(2026, 1, 8),
              ),
            ],
            measurementUnit: MeasurementUnit.metric,
            onTap: onTap,
          ),
        ),
      ),
    );
  }

  group('WeightDeltaChip', () {
    testWidgets('renders the delta and invokes onTap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildSubject(onTap: () => tapped = true));
      await tester.pumpAndSettle();

      expect(find.text('-2.0 kg'), findsOneWidget);

      await tester.tap(find.byType(WeightDeltaChip));
      expect(tapped, isTrue);
    });

    testWidgets('enforces the 48dp minimum tap target', (tester) async {
      await tester.pumpWidget(buildSubject(onTap: () {}));
      await tester.pumpAndSettle();

      final size = tester.getSize(find.byType(InkWell));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    });
  });
}
