import 'package:flutter/material.dart';

import '../app_model.dart';
import '../format.dart';
import 'login.dart';
import '../widgets/ui.dart';

class BusinessesScreen extends StatefulWidget {
  const BusinessesScreen({super.key});

  @override
  State<BusinessesScreen> createState() => _BusinessesScreenState();
}

class _BusinessesScreenState extends State<BusinessesScreen> {
  List<Json> _items = [];
  String _error = '';
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await AppScope.of(
        context,
        listen: false,
      ).session.api.get('/admin/businesses');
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
    final model = AppScope.of(context);
    final query = _query.trim().toLowerCase();
    final items = query.isEmpty
        ? _items
        : _items
              .where(
                (b) => '${text(b['name'])} ${text(b['slug'])}'
                    .toLowerCase()
                    .contains(query),
              )
              .toList();
    return PageScroll(
      onRefresh: _load,
      header: const PageHeader(
        'Negocios',
        subtitle: 'Tiendas registradas en Absolute POS',
      ),
      children: [
        SearchField(
          hint: 'Buscar por nombre o slug',
          onChanged: (value) => setState(() => _query = value),
        ),
        SectionLabel(
          _loading
              ? 'Cargando'
              : '${items.length} ${items.length == 1 ? 'negocio' : 'negocios'}',
          trailing: PrimaryButton(
            'Nueva tienda',
            icon: Icons.add_rounded,
            compact: true,
            onPressed: () => _create(context),
          ),
        ),
        ErrorText(_error, onRetry: _load),
        if (_loading) const Loading(),
        if (!_loading && _items.isEmpty)
          const EmptyText(
            'Todavía no hay negocios registrados.',
            icon: Icons.storefront_outlined,
          ),
        if (!_loading && _items.isNotEmpty && items.isEmpty)
          const EmptyText(
            'Ningún negocio coincide.',
            icon: Icons.search_off_rounded,
          ),
        if (items.isNotEmpty)
          Reveal(
            child: ListGroup(
              children: [
                for (final business in items)
                  ListRow(
                    leading: LetterTile(
                      LetterTile.initials(text(business['name'])),
                    ),
                    title: text(business['name']),
                    subtitle:
                        '/${text(business['slug'])} · ${business['userCount'] ?? 0} usuarios · ${business['activeLicenseCount'] ?? 0} licencias activas',
                    chevron: true,
                    onTap: () =>
                        model.push(Place('business', id: text(business['id']))),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _create(BuildContext context) async {
    await showSheet(
      context,
      title: 'Nueva tienda',
      child: _NewBusinessForm(onCreated: _load),
    );
  }
}

class _NewBusinessForm extends StatefulWidget {
  const _NewBusinessForm({required this.onCreated});
  final Future<void> Function() onCreated;

  @override
  State<_NewBusinessForm> createState() => _NewBusinessFormState();
}

class _NewBusinessFormState extends State<_NewBusinessForm> {
  final _name = TextEditingController();
  final _slug = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPhone = TextEditingController();
  final _password = TextEditingController();
  bool _slugTouched = false;
  bool _saving = false;
  String _error = '';

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _ownerName.dispose();
    _ownerEmail.dispose();
    _ownerPhone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_password.text.trim().isNotEmpty && _password.text.trim().length < 6) {
      setState(() => _error = 'La contraseña debe tener al menos 6 caracteres');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    final navigator = Navigator.of(context);
    final host = navigator.context;
    try {
      final api = AppScope.of(context, listen: false).session.api;
      final body = {
        'name': _name.text.trim(),
        'slug': _slug.text.trim(),
        'ownerName': _ownerName.text.trim(),
        'ownerEmail': _ownerEmail.text.trim(),
        'ownerPhone': _ownerPhone.text.trim(),
        if (_password.text.trim().isNotEmpty) 'password': _password.text.trim(),
      };
      final result = asJson(
        await api.send('/admin/businesses', method: 'POST', body: body),
      );
      if (!host.mounted) return;
      final owner = asJson(result['owner']);
      final password = text(owner['temporaryPassword'], _password.text.trim());
      navigator.pop();
      await showSecret(
        host,
        title: 'Dueño creado',
        lines: ['Usuario: ${text(owner['username'])}', 'Contraseña: $password'],
        copyText: 'Usuario: ${text(owner['username'])}\nContraseña: $password',
      );
      await widget.onCreated();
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
        LabeledField(
          label: 'Nombre',
          controller: _name,
          onChanged: (value) {
            if (!_slugTouched) _slug.text = slugify(value);
          },
        ),
        LabeledField(
          label: 'Slug',
          controller: _slug,
          mono: true,
          onChanged: (_) => _slugTouched = true,
        ),
        LabeledField(label: 'Nombre del dueño', controller: _ownerName),
        LabeledField(
          label: 'Correo del dueño',
          controller: _ownerEmail,
          keyboardType: TextInputType.emailAddress,
        ),
        LabeledField(
          label: 'Teléfono',
          controller: _ownerPhone,
          keyboardType: TextInputType.phone,
        ),
        LabeledField(
          label: 'Contraseña (opcional)',
          controller: _password,
          obscure: true,
        ),
        ErrorText(_error),
        const SizedBox(height: 4),
        PrimaryButton(
          _saving ? 'Guardando...' : 'Crear tienda',
          expand: true,
          loading: _saving,
          onPressed: _submit,
        ),
      ],
    );
  }
}
