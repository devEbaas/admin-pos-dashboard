import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:flutter/services.dart';

import 'app_model.dart';
import 'screens/intro.dart';
import 'screens/lock.dart';
import 'screens/login.dart';
import 'screens/shell.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(AdminApp(model: AppModel()));
}

class AdminApp extends StatefulWidget {
  const AdminApp({super.key, required this.model});
  final AppModel model;

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> with WidgetsBindingObserver {
  bool _introDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.model.boot();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.model.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) widget.model.lockIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      model: widget.model,
      child: Builder(
        builder: (context) {
          final model = AppScope.of(context);
          return MaterialApp(
            title: 'Absolute Admin',
            debugShowCheckedModeBanner: false,
            theme: buildTheme(),
            // Español de México: selector de fechas, textos de Material.
            locale: const Locale('es', 'MX'),
            supportedLocales: const [Locale('es', 'MX'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: Builder(
              builder: (context) => AnimatedSwitcher(
                duration: Motion.of(context, Motion.enter),
                switchInCurve: Motion.ease,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.97, end: 1.0).animate(animation),
                    child: child,
                  ),
                ),
                child: _gate(model),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _gate(AppModel model) {
    if (!model.ready || !_introDone) {
      return IntroScreen(
        key: const ValueKey('intro'),
        ready: model.ready,
        onFinished: () => setState(() => _introDone = true),
      );
    }
    if (!model.session.hasToken || model.forcePassword) {
      return const LoginScreen(key: ValueKey('login'));
    }
    if (model.locked) {
      return LockScreen(key: ValueKey('lock-${model.lockGeneration}'));
    }
    return const Shell(key: ValueKey('shell'));
  }
}
