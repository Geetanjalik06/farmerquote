import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:farmer_app/core/constants/app_strings.dart';
import 'package:farmer_app/app/router.dart';
import 'package:farmer_app/app/theme.dart';

class FarmerQuoteApp extends ConsumerWidget {
  const FarmerQuoteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      theme: appTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
