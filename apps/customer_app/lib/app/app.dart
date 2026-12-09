import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/domain/theme_provider.dart';
import 'router.dart';

class CleanHouseCustomerApp extends ConsumerWidget {
  const CleanHouseCustomerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(customerRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'Clean House',
      debugShowCheckedModeBanner: false,
      theme: ChTheme.light(),
      darkTheme: ChTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
