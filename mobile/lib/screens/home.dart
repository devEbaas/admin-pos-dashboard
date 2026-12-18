import 'package:flutter/material.dart';

import '../format.dart';
import '../widgets/ui.dart';
import 'login.dart';

/// Resumen de la app actual. Los datos salen del objeto de la app en `GET /admin/apps`.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final app = model.currentApp;
    if (app == null) return const EmptyText('Elige una app.');
    final stats = asJson(app['stats']);
    final keys = asListOfStrings(app['sections']);
    final loaded = model.appsLoaded;
    String count(dynamic value) => loaded ? fmtCount(value) : '…';

    final todo = <_Tile>[
      if (keys.contains('license-requests'))
        _Tile(
          'Licencias por aprobar',
          stats['licensesToApprove'],
          'licenses',
          Icons.key_rounded,
        )
      else if (keys.contains('offline-licenses'))
        _Tile(
          'Licencias offline por aprobar',
          stats['licensesToApprove'],
          'offline',
          Icons.key_rounded,
        ),
      if (keys.contains('demo-requests'))
        _Tile(
          'Demos por contactar',
          stats['leadsToContact'],
          'demos',
          Icons.inbox_rounded,
        ),
    ];
    final businessesPlace = keys.contains('comanda-businesses')
        ? 'comanda'
        : keys.contains('businesses')
        ? 'businesses'
        : null;
    final network = <_Tile>[
      if (businessesPlace != null) ...[
        _Tile(
          'Negocios',
          stats['businesses'],
          businessesPlace,
          Icons.storefront_rounded,
        ),
        _Tile(
          activeLabel(app),
          stats['activeLicenses'],
          null,
          Icons.verified_rounded,
        ),
      ],
    ];

    return PageScroll(
      onRefresh: model.refreshApps,
      header: Reveal(
        child: PageHeader('Resumen', subtitle: text(app['tagline'])),
      ),
      children: [
        ErrorText(model.appsError, onRetry: model.refreshApps),
        if (todo.isEmpty && network.isEmpty)
          const Reveal(
            index: 1,
            child: EmptyState(
              title: 'Todavía sin datos',
              message: 'Esta app todavía no tiene negocios, licencias ni leads en la consola.',
            ),
          ),
        if (todo.isNotEmpty) ...[
          const SectionLabel('Por atender'),
          _TileRow(
            first: 1,
            tiles: [
              for (final tile in todo)
                StatTile(
                  label: tile.label,
                  value: count(tile.value),
                  icon: tile.icon,
                  highlight: loaded && tile.value is num && tile.value != 0,
                  caption: 'Ver',
                  onTap: () => model.openPlace(tile.place!),
                ),
            ],
          ),
        ],
        if (network.isNotEmpty) ...[
          SectionLabel('Red de ${text(app['name'])}'),
          _TileRow(
            first: 3,
            tiles: [
              for (final tile in network)
                StatTile(
                  label: tile.label,
                  value: count(tile.value),
                  icon: tile.icon,
                  onTap: tile.place == null
                      ? null
                      : () => model.openPlace(tile.place!),
                ),
            ],
          ),
        ],
        if (keys.contains('generate-key') || businessesPlace != null) ...[
          const SectionLabel('Accesos rápidos'),
          Reveal(
            index: 5,
            child: ListGroup(
              children: [
                if (keys.contains('generate-key'))
                  ListRow(
                    icon: Icons.vpn_key_outlined,
                    title: 'Generar clave',
                    subtitle: 'Para instalaciones offline puro',
                    chevron: true,
                    onTap: () => model.openPlace('generate'),
                  ),
                if (businessesPlace != null)
                  ListRow(
                    icon: Icons.add_business_outlined,
                    title: keys.contains('comanda-businesses')
                        ? 'Nuevo negocio'
                        : 'Nueva tienda',
                    subtitle: 'Desde la lista de negocios',
                    chevron: true,
                    onTap: () => model.openPlace(businessesPlace),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Mosaicos de dos en dos, con entrada escalonada.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.tiles, required this.first});
  final List<Widget> tiles;
  final int first;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(
                child: Reveal(index: first + i, child: tiles[i]),
              ),
              Expanded(
                child: i + 1 < tiles.length
                    ? Reveal(index: first + i + 1, child: tiles[i + 1])
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(spacing: 12, children: rows);
  }
}

class _Tile {
  const _Tile(this.label, this.value, this.place, this.icon);
  final String label;
  final dynamic value;
  final String? place;
  final IconData icon;
}
