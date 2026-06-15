import 'package:flutter/material.dart';

import '../core/theme/theme.dart';
import 'routes.dart';

class WicaraApp extends StatelessWidget {
  const WicaraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'WICARA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
