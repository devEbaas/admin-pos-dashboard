import 'package:flutter/material.dart';

import '../navigation/app_tabs.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'licenses.dart';
import 'login.dart';

/// Tab Licencias: junta Solicitudes, Offline y Generar (las que tenga la app)
/// detrás de un control segmentado.
class LicensesTab extends StatelessWidget {
  const LicensesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final segments = licenseSegmentsFor(model.currentApp);
    final current = model.currentLicenseSegment;
    if (current == null) {
      return const EmptyText('Esta app no maneja licencias desde la consola.');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PageHeader('Licencias'),
              if (segments.length > 1)
                SegmentedTabs<String>(
                  segments: [
                    for (final s in segments) Segment(s.place, s.label),
                  ],
                  value: current,
                  onChanged: model.selectLicenseSegment,
                ),
            ],
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: Motion.of(context, Motion.tab),
            child: KeyedSubtree(
              key: ValueKey(current),
              child: switch (current) {
                'licenses' => const LicenseRequestsScreen(),
                'offline' => const OfflineLicensesScreen(),
                _ => const GenerateKeyScreen(),
              },
            ),
          ),
        ),
      ],
    );
  }
}
