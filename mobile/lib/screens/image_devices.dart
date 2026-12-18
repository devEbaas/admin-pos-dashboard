import 'package:flutter/material.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import 'login.dart';

/// Terminales del servicio de imágenes del POS de escritorio: generar el
/// código de activación de un solo uso y revocar PCs. El código lo crea el
/// Worker (vía backend); aquí solo se muestra una vez.
class ImageDevicesScreen extends StatefulWidget {
  const ImageDevicesScreen({super.key});

  @override
  State<ImageDevicesScreen> createState() => _ImageDevicesScreenState();
}

class _ImageDevicesScreenState extends State<ImageDevicesScreen> {
  List<Json> _devices = [];
  Json? _code;
  String _error = '';
  String _codeError = '';
  bool _loading = true;
  bool _generating = false;
  bool _copied = false;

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
      ).session.api.get('/admin/image-devices');
      if (!mounted) return;
      setState(() {
        _devices = asList(asJson(data)['devices']);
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

  Future<void> _generate() async {
    setState(() {
      _generating = true;
      _codeError = '';
      _copied = false;
    });
    try {
      final result = asJson(
        await AppScope.of(context, listen: false).session.api.send(
          '/admin/image-devices/activation-codes',
          method: 'POST',
        ),
      );
      if (!mounted) return;
      setState(() => _code = result);
    } catch (err) {
      if (mounted) setState(() => _codeError = '$err');
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Future<void> _revoke(Json device) async {
    final name = text(device['name'], 'esta terminal');
    if (!await confirm(
      context,
      '¿Revocar "$name"? Esa PC ya no podrá subir fotos.',
      action: 'Revocar',
    )) {
      return;
    }
    if (!mounted) return;
    try {
      await AppScope.of(context, listen: false).session.api.send(
        '/admin/image-devices/${device['id']}/revoke',
        method: 'POST',
      );
      await _load();
    } catch (err) {
      if (mounted) setState(() => _error = '$err');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScroll(
      onRefresh: _load,
      header: const PageHeader(
        'Terminales de imágenes',
        subtitle: 'Cada PC del POS necesita un código para poder subir fotos de productos.',
      ),
      children: [
        PrimaryButton(
          _generating ? 'Generando...' : 'Generar código',
          expand: true,
          loading: _generating,
          onPressed: _generate,
        ),
        const SizedBox(height: 12),
        ErrorText(_codeError),
        if (text(_code?['code']).isNotEmpty) _codeCard(context),
        const SectionLabel('Terminales'),
        ErrorText(_error),
        if (_loading && _devices.isEmpty)
          const Center(child: CircularProgressIndicator())
        else if (_devices.isEmpty && _error.isEmpty)
          const EmptyText('Aún no hay terminales registradas.')
        else if (_devices.isNotEmpty)
          ListGroup(
            children: [
              for (final device in _devices)
                ListRow(
                  icon: Icons.computer_outlined,
                  title: text(device['name'], 'Sin nombre'),
                  subtitle: _subtitle(device),
                  trailing: device['active'] == true
                      ? const StatusBadge('Activa', tone: 'success')
                      : const StatusBadge('Revocada'),
                  onTap: device['active'] == true
                      ? () => _revoke(device)
                      : null,
                ),
            ],
          ),
      ],
    );
  }

  Widget _codeCard(BuildContext context) {
    final code = text(_code?['code']);
    final theme = Theme.of(context).textTheme;
    return Reveal(
      child: AppCard(
        tinted: true,
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Text('CÓDIGO DE ACTIVACIÓN', style: theme.labelSmall),
            const SizedBox(height: 8),
            SelectableText(
              code,
              style: monoStyle(
                context,
                size: 30,
                color: AppColors.text,
              ).copyWith(letterSpacing: 4, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Vence en ',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                CountdownText(
                  DateTime.tryParse(text(_code?['expiresAt'])),
                  style: monoStyle(context, size: 13, color: AppColors.text),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GhostButton(
              _copied ? 'Copiado' : 'Copiar',
              expand: true,
              icon: _copied ? Icons.check_rounded : Icons.copy_rounded,
              onPressed: () async {
                await copyText(code);
                if (mounted) setState(() => _copied = true);
              },
            ),
            const SizedBox(height: 10),
            const Muted(
              'En el POS: Configuración → Imágenes de productos → Código de activación → Registrar. Sirve una sola vez.',
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(Json device) {
    final uploads = device['uploads'];
    final lastSeen = device['lastSeenAt'];
    final parts = [
      'Alta ${formatDateTime(device['createdAt'])}',
      lastSeen == null
          ? 'Sin subidas'
          : 'Última subida ${relativeTime(lastSeen)} · ${fmtCount(uploads)} fotos',
    ];
    return parts.join(' · ');
  }
}
