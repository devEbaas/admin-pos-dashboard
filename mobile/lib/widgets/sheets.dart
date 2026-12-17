import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../format.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';
import 'feedback.dart';

/// Pide confirmación en una hoja inferior. Devuelve true si se confirmó.
Future<bool> confirm(
  BuildContext context,
  String message, {
  String action = 'Confirmar',
  bool danger = true,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 22),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: GhostButton(
                    'Cancelar',
                    expand: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                Expanded(
                  child: danger
                      ? GhostButton(
                          action,
                          expand: true,
                          danger: true,
                          onPressed: () => Navigator.pop(context, true),
                        )
                      : PrimaryButton(
                          action,
                          expand: true,
                          onPressed: () => Navigator.pop(context, true),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result == true;
}

/// Hoja inferior con título, para formularios cortos.
Future<void> showSheet(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    ),
  );
}

/// Muestra un secreto que no se vuelve a ver (contraseña inicial, etc.).
Future<void> showSecret(
  BuildContext context, {
  required String title,
  required List<String> lines,
  required String copyText,
}) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isDismissible: false,
    enableDrag: false,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(sheetContext).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  for (final line in lines)
                    SelectableText(
                      line,
                      style: monoStyle(sheetContext, color: AppColors.text),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Muted(
              'Se muestra una sola vez. No se puede recuperar después.',
            ),
            const SizedBox(height: 20),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: GhostButton(
                    'Copiar',
                    expand: true,
                    icon: Icons.copy_rounded,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: copyText));
                      showToast(sheetContext, 'Copiado');
                    },
                  ),
                ),
                Expanded(
                  child: PrimaryButton(
                    'Listo',
                    expand: true,
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> copyText(String value) =>
    Clipboard.setData(ClipboardData(text: value));

/// Contacto tocable (teléfono, correo o WhatsApp) o texto plano.
Widget contactLine(dynamic contact) {
  final parsed = ContactLink.parse(contact);
  if (parsed == null) return const Text('—');
  if (parsed.href == null) return Text(parsed.label);
  return Builder(
    builder: (context) => InkWell(
      onTap: () => launchUrl(
        Uri.parse(parsed.href!),
        mode: LaunchMode.externalApplication,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          parsed.label,
          style: TextStyle(
            color: AppPalette.of(context).accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ),
  );
}

/// Cuenta regresiva que se actualiza cada segundo.
class CountdownText extends StatefulWidget {
  const CountdownText(this.expiresAt, {super.key, this.style});
  final DateTime? expiresAt;
  final TextStyle? style;

  @override
  State<CountdownText> createState() => _CountdownTextState();
}

class _CountdownTextState extends State<CountdownText> {
  @override
  void initState() {
    super.initState();
    _tick();
  }

  void _tick() {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(_tick);
    });
  }

  @override
  Widget build(BuildContext context) {
    final expires = widget.expiresAt;
    if (expires == null) return Text('—', style: widget.style);
    return Text(formatCountdown(expires), style: widget.style);
  }
}
