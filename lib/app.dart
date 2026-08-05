import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/auth_wrapper.dart';
import 'features/navigation/presentation/pages/home_page.dart';
import 'services/home_widget_service.dart';
import 'services/mpin_service.dart';
import 'services/theme_service.dart';

class FinanceOSApp extends StatefulWidget {
  const FinanceOSApp({super.key});

  @override
  State<FinanceOSApp> createState() => _FinanceOSAppState();
}

class _FinanceOSAppState extends State<FinanceOSApp>
    with WidgetsBindingObserver {
  final ThemeService _themeService = ThemeService.instance;
  final MpinService _mpin = MpinService.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // ignore: unawaited_futures
      HomeWidgetService.instance.update();
    }
    if (state == AppLifecycleState.paused) {
      if (_mpin.isEnabled && _mpin.hasMpin) {
        _mpin.lock();
      }
      final cache = PaintingBinding.instance.imageCache;
      cache.clear();
      cache.clearLiveImages();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      final cache = PaintingBinding.instance.imageCache;
      cache.clear();
      cache.clearLiveImages();
    }
  }

  @override
  void didHaveMemoryPressure() {
    final cache = PaintingBinding.instance.imageCache;
    cache.clear();
    cache.clearLiveImages();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _themeService,
      child: const AuthWrapper(),
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'FinanceOS',
          themeMode: _themeService.themeMode,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          home: child,
        );
      },
    );
  }
}

class FinanceOSHome extends StatelessWidget {
  const FinanceOSHome({super.key});

  @override
  Widget build(BuildContext context) {
    return const HomePage();
  }
}
