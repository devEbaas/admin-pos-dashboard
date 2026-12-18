import 'package:flutter/material.dart';

import '../app_model.dart';
import '../format.dart';
import 'login.dart';
import '../widgets/ui.dart';

class ComandaScreen extends StatefulWidget {
  const ComandaScreen({super.key});

  @override
  State<ComandaScreen> createState() => _ComandaScreenState();
}

class _ComandaScreenState extends State<ComandaScreen> {
  List<Json> _items = [];
  String _query = '';
  String _error = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/admin/comanda/businesses');
      if (!mounted) return;
      setState(() {
        _items = asList(data);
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
    final model = AppScope.of(context);
    final q = _query.trim().toLowerCase();
    final visible = _items
        .where(
          (item) => q.isEmpty || text(item['name']).toLowerCase().contains(q),
        )
        .toList();
    final withCaja = _items.where((item) => item['activeCaja'] != null).length;
    final online = _items
        .where((item) => asJson(item['activeCaja'])['connected'] == true)
        .length;
    return PageScroll(
      onRefresh: _load,
      header: const PageHeader(
        'Negocios y cajas',
        subtitle: 'Cada negocio tiene una caja activa; las comanderas se emparejan con esa caja.',
      ),
      children: [
        if (_items.isNotEmpty) ...[
          Reveal(
            child: Row(
              spacing: 10,
              children: [
                Expanded(
                  child: _Count(label: 'Negocios', value: _items.length),
                ),
                Expanded(
                  child: _Count(label: 'Con caja', value: withCaja),
                ),
                Expanded(
                  child: _Count(label: 'En línea', value: online),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SearchField(onChanged: (value) => setState(() => _query = value)),
        ],
        SectionLabel(
          _loading
              ? 'Cargando'
              : '${visible.length} ${visible.length == 1 ? 'negocio' : 'negocios'}',
          trailing: PrimaryButton(
            'Nuevo negocio',
            icon: Icons.add_rounded,
            compact: true,
            onPressed: () => _create(context),
          ),
        ),
        ErrorText(_error, onRetry: _load),
        if (_loading) const Loading(),
        if (!_loading && _error.isEmpty && _items.isEmpty)
          const EmptyText(
            'Todavía no hay negocios.',
            icon: Icons.storefront_outlined,
          ),
        if (!_loading && visible.isEmpty && _items.isNotEmpty)
          const EmptyText(
            'Ningún negocio coincide.',
            icon: Icons.search_off_rounded,
          ),
        if (visible.isNotEmpty)
          Reveal(
            index: 1,
            child: ListGroup(
              children: [
                for (final business in visible)
                  ListRow(
                    leading: LetterTile(
                      LetterTile.initials(text(business['name'])),
                    ),
                    title: text(business['name']),
                    subtitle:
                        '${_cajaLine(business)} · ${business['cajasTotal'] ?? 0} cajas',
                    trailing: _status(business),
                    onTap: () => model.push(
                      Place('comandaBusiness', id: text(business['id'])),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _status(Json business) {
    final caja = asJson(business['activeCaja']);
    if (caja.isEmpty) return const StatusBadge('Sin caja');
    return caja['connected'] == true
        ? const StatusBadge('En línea', tone: 'success')
        : const StatusBadge('Sin conexión');
  }

  String _cajaLine(Json business) {
    final caja = asJson(business['activeCaja']);
    if (caja.isEmpty) return 'Sin caja';
    final connection = caja['connected'] == true
        ? 'En línea'
        : 'Última conexión ${relativeTime(caja['lastSeenAt'])}';
    final version = text(caja['appVersion']);
    return '${text(caja['name'])}${version.isEmpty ? '' : ' · $version'} · $connection';
  }

  Future<void> _create(BuildContext context) async {
    await showSheet(
      context,
      title: 'Nuevo negocio',
      child: _NewComandaForm(
        onCreated: (id) {
          AppScope.of(
            context,
            listen: false,
          ).push(Place('comandaBusiness', id: id));
        },
      ),
    );
  }
}

class _NewComandaForm extends StatefulWidget {
  const _NewComandaForm({required this.onCreated});
  final void Function(String id) onCreated;

  @override
  State<_NewComandaForm> createState() => _NewComandaFormState();
}

class _NewComandaFormState extends State<_NewComandaForm> {
  final _name = TextEditingController();
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'El nombre es obligatorio');
      return;
    }
    if (name.length > 120) {
      setState(() => _error = 'El nombre no puede pasar de 120 caracteres');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final created = asJson(
        await api.send(
          '/admin/comanda/businesses',
          method: 'POST',
          body: {'name': name},
        ),
      );
      if (!mounted) return;
      Navigator.pop(context);
      widget.onCreated(text(created['id']));
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledField(label: 'Nombre', controller: _name),
        ErrorText(_error),
        PrimaryButton(
          _saving ? 'Guardando...' : 'Crear',
          expand: true,
          loading: _saving,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: theme.headlineSmall),
          Text(label, style: theme.bodySmall),
        ],
      ),
    );
  }
}
