import 'package:flutter/material.dart';

import '../app_model.dart';
import '../format.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/ui.dart';
import 'billing.dart';
import 'business_detail.dart';
import 'businesses.dart';
import 'comanda.dart';
import 'comanda_detail.dart';
import 'home.dart';
import 'hub.dart';
import 'image_devices.dart';
import 'leads.dart';
import 'licenses_tab.dart';
import 'login.dart';
import 'more.dart';
import 'platform.dart';

/// Contenedor de todo lo que se ve con sesión abierta.
/// Sin app: el hub y las pantallas de plataforma. Con app: tabs y barra flotante.
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final accent = model.inApp
        ? parseHex(text(model.currentApp?['accent'])) ?? AppColors.platform
        : AppColors.platform;
    return AnimatedTheme(
      data: buildTheme(accent: accent),
      duration: Motion.of(context, Motion.indicator),
      child: PopScope(
        canPop: !model.canGoBack,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) model.back();
        },
        child: AnimatedSwitcher(
          duration: Motion.of(context, Motion.enter),
          reverseDuration: Motion.of(context, Motion.exit),
          switchInCurve: Motion.ease,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.94, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: model.inApp
              ? _AppLevel(key: ValueKey(model.appSlug))
              : const _HubLevel(key: ValueKey('hub')),
        ),
      ),
    );
  }
}

class _HubLevel extends StatelessWidget {
  const _HubLevel({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final detail = model.stack.isNotEmpty;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (detail)
              BackHeader(title: model.titleFor(model.place), onBack: model.back)
            else
              BrandHeader(
                trailing: IconCircleButton(
                  icon: Icons.person_outline_rounded,
                  label: 'Configuración',
                  onPressed: () => model.openPlace('settings'),
                ),
              ),
            Expanded(
              child: _StackView(root: const HubScreen(), places: model.stack),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppLevel extends StatelessWidget {
  const _AppLevel({super.key});

  @override
  Widget build(BuildContext context) {
    final model = AppScope.of(context);
    final app = model.currentApp;
    final tabs = model.tabs;
    final current = tabs.any((t) => t.tab == model.tab)
        ? model.tab
        : AppTab.overview;
    final detail = model.stack.isNotEmpty;
    final name = text(app?['name'], 'App');
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (detail)
              BackHeader(title: model.titleFor(model.place), onBack: model.back)
            else
              AppChipHeader(
                letter: text(app?['letter'], '?'),
                name: name,
                onTap: () => model.openPlace('hub'),
              ),
            Expanded(
              child: _FadeOnChange(
                value: current,
                child: IndexedStack(
                  index: tabs.indexWhere((t) => t.tab == current),
                  children: [
                    for (final spec in tabs)
                      TickerMode(
                        enabled: spec.tab == current,
                        child: _StackView(
                          root: _rootFor(spec.tab, model),
                          places: model.stackFor(spec.tab),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: FloatingTabBar(
        tabs: tabs,
        current: current,
        onSelect: model.selectTab,
        letter: text(app?['letter'], '?'),
        appName: name,
        onApp: () => model.openPlace('hub'),
      ),
    );
  }

  Widget _rootFor(AppTab tab, AppModel model) => switch (tab) {
    AppTab.overview => const HomeScreen(),
    AppTab.businesses =>
      asListOfStrings(model.currentApp?['sections'])
              .contains('comanda-businesses')
          ? const ComandaScreen()
          : const BusinessesScreen(),
    AppTab.licenses => const LicensesTab(),
    AppTab.leads => const DemosScreen(),
    AppTab.more => const MoreScreen(),
  };
}

/// Pantalla raíz siempre montada (conserva scroll y datos) y, encima, el último detalle apilado.
class _StackView extends StatelessWidget {
  const _StackView({required this.root, required this.places});
  final Widget root;
  final List<Place> places;

  @override
  Widget build(BuildContext context) {
    final top = places.isEmpty ? null : places.last;
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: top != null,
          child: TickerMode(enabled: top == null, child: root),
        ),
        AnimatedSwitcher(
          duration: Motion.of(context, Motion.enter),
          reverseDuration: Motion.of(context, Motion.exit),
          switchInCurve: Motion.ease,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: top == null
              ? const SizedBox.shrink(key: ValueKey('root'))
              : KeyedSubtree(
                  key: ValueKey('${places.length}:${top.name}:${top.id}'),
                  child: _detailFor(top),
                ),
        ),
      ],
    );
  }

  Widget _detailFor(Place place) => switch (place.name) {
    'business' => BusinessDetailScreen(id: place.id!),
    'comandaBusiness' => ComandaDetailScreen(id: place.id!),
    'billing' => BillingScreen(
      app: place.app ?? 'absolute-pos',
      businessId: place.id!,
      businessName: place.title ?? '',
      suggestedPhone: place.phone,
    ),
    'metrics' => const MetricsScreen(),
    'quotes' => const QuotesScreen(),
    'admins' => const AdminsScreen(),
    'imageDevices' => const ImageDevicesScreen(),
    'settings' => const SettingsScreen(),
    _ => const EmptyText('Pantalla no disponible.'),
  };
}

/// Fundido corto cada vez que cambia [value] (cambio de tab).
class _FadeOnChange<T> extends StatefulWidget {
  const _FadeOnChange({required this.value, required this.child});
  final T value;
  final Widget child;

  @override
  State<_FadeOnChange<T>> createState() => _FadeOnChangeState<T>();
}

class _FadeOnChangeState<T> extends State<_FadeOnChange<T>>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.tab,
    value: 1,
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  @override
  void didUpdateWidget(covariant _FadeOnChange<T> old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value && !Motion.reduced(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
