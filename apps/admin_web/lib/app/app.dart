import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/domain/admin_theme_provider.dart';
import 'router.dart';

class CleanHouseAdminApp extends ConsumerWidget {
  const CleanHouseAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(adminRouterProvider);
    final themeMode = ref.watch(adminThemeModeProvider);
    return MaterialApp.router(
      title: 'Clean House Admin',
      debugShowCheckedModeBanner: false,
      theme: ChTheme.light(),
      darkTheme: ChTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
