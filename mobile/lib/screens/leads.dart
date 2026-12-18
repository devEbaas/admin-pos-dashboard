import 'package:flutter/material.dart';

import '../catalog.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import 'login.dart';
import '../widgets/ui.dart';

class DemosScreen extends StatefulWidget {
  const DemosScreen({super.key});

  @override
  State<DemosScreen> createState() => _DemosScreenState();
}

class _DemosScreenState extends State<DemosScreen> {
  List<Json> _items = [];
  bool _showAll = false;
  bool _loading = true;
  String _error = '';
  String? _acting;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final slug = AppScope.of(context, listen: false).appSlug ?? 'absolute-pos';
    setState(() => _loading = true);
    try {
      final params = <String, String>{'app': slug};
      if (!_showAll) params['contacted'] = 'false';
      final query = Uri(queryParameters: params).query;
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/admin/demo-requests?$query');
      if (!mounted) return;
      setState(() {
        _items = asList(data);
        _error = '';
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context).currentApp;
    return PageScroll(
      onRefresh: _load,
      header: const PageHeader(
        'Leads',
        subtitle:
            'Solicitudes de demo del formulario público del sitio de marketing',
      ),
      children: [
        SectionLabel(_showAll ? 'Todas' : 'Por atender', trailing: _toggle()),
        ErrorText(_error, onRetry: _load),
        if (_loading) const Loading(),
        if (!_loading && _items.isEmpty)
          EmptyText(
            _showAll
                ? 'Todavía no hay solicitudes de demo.'
                : 'No hay solicitudes pendientes.',
            icon: Icons.inbox_outlined,
          ),
        for (final (i, row) in _items.indexed)
          Reveal(index: i, child: _card(row, app)),
      ],
    );
  }

  Widget _toggle() => GhostButton(
    _showAll ? 'Ver solo pendientes' : 'Ver todas',
    compact: true,
    onPressed: () {
      _showAll = !_showAll;
      _load();
    },
  );

  Widget _card(Json row, Json? app) {
    final contacted = row['contacted'] == true;
    final acting = _acting == row['id'];
    final rowApp = text(row['app']);
    final edition = rowApp.isNotEmpty && rowApp != 'absolute-pos'
        ? text(app?['name'], rowApp)
        : editionLabel(row['edition'], null);
    final theme = Theme.of(context).textTheme;
    final name = text(row['name']);
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 12,
            children: [
              LetterTile(LetterTile.initials(name), round: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.titleSmall?.copyWith(fontSize: 15.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      text(row['businessName'], '—'),
                      style: theme.bodyMedium?.copyWith(fontSize: 13),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                contacted ? 'Contactada' : 'Pendiente',
                tone: contacted ? 'success' : 'accent',
              ),
            ],
          ),
          const SizedBox(height: 10),
          contactLine(row['contact']),
          const SizedBox(height: 8),
          Row(
            spacing: 8,
            children: [
              Flexible(child: TagChip(edition)),
              Text(relativeTime(row['createdAt']), style: theme.bodySmall),
            ],
          ),
          if (!contacted) ...[
            const SizedBox(height: 14),
            GhostButton(
              acting ? 'Guardando...' : 'Marcar contactada',
              expand: true,
              loading: acting,
              icon: Icons.check_rounded,
              onPressed: () => _contact(row),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _contact(Json row) async {
    setState(() => _acting = text(row['id']));
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/demo-requests/${row['id']}/contacted',
        method: 'POST',
      );
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _acting = null);
    }
  }
}

class QuotesScreen extends StatefulWidget {
  const QuotesScreen({super.key});

  @override
  State<QuotesScreen> createState() => _QuotesScreenState();
}

class _QuotesScreenState extends State<QuotesScreen> {
  List<Json> _items = [];
  bool _showAll = false;
  bool _loading = true;
  String _error = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final query = _showAll ? '' : '?contacted=false';
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/admin/web-quote-requests$query');
      if (!mounted) return;
      setState(() {
        _items = asList(data);
        _error = '';
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      onRefresh: _load,
      children: [
        const Muted(
          'Confirmaciones enviadas desde una cotización del sitio de marketing.',
        ),
        SectionLabel(
          _showAll ? 'Todas' : 'Por contactar',
          trailing: GhostButton(
            _showAll ? 'Ver solo pendientes' : 'Ver todas',
            compact: true,
            onPressed: () {
              _showAll = !_showAll;
              _load();
            },
          ),
        ),
        ErrorText(_error, onRetry: _load),
        if (_loading) const Loading(),
        if (!_loading && _items.isEmpty)
          EmptyText(
            _showAll
                ? 'Todavía no hay cotizaciones confirmadas.'
                : 'No hay confirmaciones pendientes.',
            icon: Icons.request_quote_outlined,
          ),
        for (final (i, row) in _items.indexed)
          Reveal(index: i, child: _card(row)),
      ],
    );
  }

  Widget _card(Json row) {
    final contacted = row['contacted'] == true;
    final confirmed = row['confirmed'] == true;
    final theme = Theme.of(context).textTheme;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: () => _open(row),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: Text(
                  text(row['name']),
                  style: theme.titleSmall?.copyWith(fontSize: 15.5),
                ),
              ),
              Text(
                text(row['quoteCode']),
                style: monoStyle(context, size: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          contactLine(row['contact']),
          const SizedBox(height: 6),
          Text(
            text(row['message'], '—'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.bodyMedium?.copyWith(fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 6,
            children: [
              StatusBadge(
                contacted ? 'Contactada' : 'Pendiente',
                tone: contacted ? 'success' : 'accent',
              ),
              if (confirmed) const StatusBadge('Confirmada', tone: 'success'),
              const Spacer(),
              Text(relativeTime(row['createdAt']), style: theme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _open(Json row) async {
    await showSheet(
      context,
      title: text(row['name']),
      child: _QuoteDetail(
        id: text(row['id']),
        load: () async {
          await _load();
          for (final item in _items) {
            if (item['id'] == row['id']) return item;
          }
          return null;
        },
      ),
    );
  }
}

class _QuoteDetail extends StatefulWidget {
  const _QuoteDetail({required this.id, required this.load});
  final String id;
  final Future<Json?> Function() load;

  @override
  State<_QuoteDetail> createState() => _QuoteDetailState();
}

class _QuoteDetailState extends State<_QuoteDetail> {
  Json? _row;
  bool _loading = true;
  String _error = '';
  bool _acting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  Future<void> _refresh() async {
    final row = await widget.load();
    if (!mounted) return;
    if (row == null) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _row = row;
      _loading = false;
    });
  }

  Future<void> _mark(String action) async {
    setState(() => _acting = true);
    try {
      final api = AppScope.of(context, listen: false).session.api;
      await api.send(
        '/admin/web-quote-requests/${widget.id}/$action',
        method: 'POST',
      );
      await _refresh();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _row == null) return const Loading();
    final row = _row!;
    final contacted = row['contacted'] == true;
    final confirmed = row['confirmed'] == true;
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${text(row['quoteCode'])} · ${formatDateTime(row['createdAt'])}',
          style: monoStyle(context, size: 12.5, color: AppColors.textMuted),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          children: [
            StatusBadge(
              contacted ? 'Contactada' : 'Pendiente',
              tone: contacted ? 'success' : 'accent',
            ),
            if (confirmed) const StatusBadge('Confirmada', tone: 'success'),
          ],
        ),
        const SectionLabel('Contacto'),
        contactLine(row['contact']),
        const SectionLabel('Mensaje'),
        Text(text(row['message'], 'Sin mensaje.'), style: theme.bodyLarge),
        const SizedBox(height: 18),
        ErrorText(_error),
        Row(
          spacing: 10,
          children: [
            if (!contacted)
              Expanded(
                child: GhostButton(
                  'Marcar contactada',
                  expand: true,
                  onPressed: _acting ? null : () => _mark('contacted'),
                ),
              ),
            if (!confirmed)
              Expanded(
                child: PrimaryButton(
                  'Marcar confirmada',
                  expand: true,
                  onPressed: _acting ? null : () => _mark('confirmed'),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
