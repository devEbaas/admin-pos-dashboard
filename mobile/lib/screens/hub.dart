import 'package:flutter/material.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

/// Todas las apps: totales de la plataforma y una tarjeta por app.
class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final loaded = model.appsLoaded;
    final toApprove = sumKnown(
      model.apps.map((app) => asJson(app['stats'])['licensesToApprove']),
    );
    final leads = sumKnown(
      model.apps.map((app) => asJson(app['stats'])['leadsToContact']),
    );
    String count(dynamic value) => loaded ? fmtCount(value) : '…';
    return PageScroll(
      onRefresh: model.refreshApps,
      header: const Reveal(
        child: PageHeader(
          'Todas las apps',
          subtitle: 'Cada app tiene sus propios negocios, licencias y leads. Elige una para administrarla.',
        ),
      ),
      children: [
        ErrorText(model.appsError, onRetry: model.refreshApps),
        Reveal(
          index: 1,
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _Total(label: 'Apps', value: '${model.apps.length}'),
              _Total(
                label: 'Licencias por aprobar',
                value: count(toApprove),
                caption: _breakdown(model.apps, 'licensesToApprove'),
              ),
              _Total(
                label: 'Leads por atender',
                value: count(leads),
                caption: _breakdown(model.apps, 'leadsToContact'),
              ),
              _Total(
                label: 'Cotizaciones web por contactar',
                value: fmtCount(model.platform['webQuotesToContact']),
                caption: 'Globales, de Absolute Systems',
                onTap: () => model.openPlace('quotes'),
              ),
            ],
          ),
        ),
        const SectionLabel('Proyectos'),
        for (final (i, app) in model.apps.indexed)
          Reveal(
            index: i + 2,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _AppCard(app: app),
            ),
          ),
        const SectionLabel('Plataforma'),
        ListGroup(
          children: [
            ListRow(
              icon: Icons.request_quote_outlined,
              title: 'Cotizaciones web',
              chevron: true,
              onTap: () => model.openPlace('quotes'),
            ),
            ListRow(
              icon: Icons.group_outlined,
              title: 'Administradores',
              chevron: true,
              onTap: () => model.openPlace('admins'),
            ),
            ListRow(
              icon: Icons.tune_rounded,
              title: 'Configuración',
              chevron: true,
              onTap: () => model.openPlace('settings'),
            ),
          ],
        ),
      ],
    );
  }

  /// "POS 2 · Comanda 1": solo apps con contador distinto de 0.
  String _breakdown(List<Json> apps, String key) {
    return apps
        .where((app) {
          final value = asJson(app['stats'])[key];
          return value is num && value != 0;
        })
        .map(
          (app) =>
              '${text(app['name']).replaceFirst('Absolute ', '')} ${asJson(app['stats'])[key]}',
        )
        .join(' · ');
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.label,
    required this.value,
    this.caption,
    this.onTap,
  });
  final String label;
  final String value;
  final String? caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.headlineMedium?.copyWith(height: 1)),
          const Spacer(),
          Text(
            label,
            maxLines: 2,
            style: theme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 12.5,
            ),
          ),
          if (caption != null && caption!.isNotEmpty)
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.bodySmall?.copyWith(fontSize: 11.5),
            ),
        ],
      ),
    );
  }
}

class _AppCard extends StatelessWidget {
  const _AppCard({required this.app});
  final Json app;

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final theme = Theme.of(context).textTheme;
    final stats = asJson(app['stats']);
    final pending = stats['pending'];
    final accent = parseHex(text(app['accent'])) ?? AppColors.platform;
    String count(dynamic value) => model.appsLoaded ? fmtCount(value) : '…';
    return AppCard(
      onTap: () => model.openApp(text(app['slug'])),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 14,
            children: [
              LetterTile(text(app['letter']), size: 48, accent: accent),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text(app['name']),
                      style: theme.titleMedium?.copyWith(fontSize: 17),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text(app['tagline']),
                      style: theme.bodySmall?.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (pending is num && pending > 0)
                Theme(
                  data: Theme.of(context)
                      .copyWith(extensions: [AppPalette(accent: accent)]),
                  child: StatusBadge(
                    pending == 1 ? '1 pendiente' : '$pending pendientes',
                    tone: 'accent',
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final platform in asListOfStrings(app['platforms']))
                TagChip(platform),
              TagChip(text(app['slug']), mono: true),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 14),
          Row(
            children: [
              _Figure(value: count(stats['businesses']), label: 'Negocios'),
              _Figure(
                value: count(stats['licensesToApprove']),
                label: 'Por aprobar',
              ),
              _Figure(value: count(stats['leadsToContact']), label: 'Leads'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${activeLabel(app)}: ${count(stats['activeLicenses'])}',
            style: theme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.titleLarge?.copyWith(fontSize: 22)),
          const SizedBox(height: 2),
          Text(label, style: theme.bodySmall),
        ],
      ),
    );
  }
}
