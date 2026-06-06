import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_theme.dart';
import 'core/router/app_router.dart';

class JhamajhamApp extends ConsumerWidget {
  const JhamajhamApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Jhamajham Deep Jyoti Mobile Shop',
      theme: buildAppTheme(),
      routerConfig: router,
    );
  }
}