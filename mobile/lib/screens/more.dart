import 'package:flutter/material.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

/// Tab Más: cuenta, reportes de la app, pantallas de plataforma y sesión.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final admin = model.session.admin;
    final name = text(
      admin?['name'],
      text(admin?['username'], 'Administrador'),
    );
    final hasMetrics = asListOfStrings(model.currentApp?['sections'])
        .contains('metrics');
    final quotes = model.platform['webQuotesToContact'];
    final palette = AppPalette.of(context);
    return PageScroll(
      onRefresh: model.refreshApps,
      header: const PageHeader('Más'),
      children: [
        AppCard(
          onTap: () => model.openPlace('settings'),
          child: Row(
            spacing: 14,
            children: [
              LetterTile(
                LetterTile.initials(name),
                size: 52,
                accent: palette.accent,
                round: true,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Muted(
                      '@${text(admin?['username'], 'admin')} · Absolute Admin',
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
        if (hasMetrics) ...[
          const SectionLabel('Reportes'),
          ListGroup(
            children: [
              ListRow(
                icon: Icons.bar_chart_rounded,
                title: 'Métricas',
                chevron: true,
                onTap: () => model.openPlace('metrics'),
              ),
            ],
          ),
        ],
        if (model.appSlug == 'absolute-pos') ...[
          const SectionLabel('Absolute POS'),
          ListGroup(
            children: [
              ListRow(
                icon: Icons.photo_camera_outlined,
                title: 'Terminales de imágenes',
                chevron: true,
                onTap: () => model.openPlace('imageDevices'),
              ),
            ],
          ),
        ],
        const SectionLabel('Plataforma'),
        ListGroup(
          children: [
            ListRow(
              icon: Icons.request_quote_outlined,
              title: 'Cotizaciones web',
              trailing: quotes is num && quotes > 0
                  ? StatusBadge('$quotes', tone: 'accent', dot: false)
                  : null,
              chevron: !(quotes is num && quotes > 0),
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
        const SectionLabel('Sesión'),
        ListGroup(
          children: [
            ListRow(
              icon: Icons.apps_rounded,
              title: 'Cambiar de app',
              chevron: true,
              onTap: () => model.openPlace('hub'),
            ),
            ListRow(
              icon: Icons.logout_rounded,
              title: 'Cerrar sesión',
              danger: true,
              onTap: () async {
                if (await confirm(
                  context,
                  '¿Cerrar sesión en este teléfono?',
                  action: 'Cerrar sesión',
                )) {
                  await model.logout();
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}
