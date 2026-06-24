import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/app_config.dart';
import 'config/router.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/repository_providers.dart';
import 'data/services/notification_service.dart';
import 'data/services/offline_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Initialize Supabase
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );

  // Initialize local services
  await OfflineStorageService().init();
  await NotificationService().init();

  runApp(const ProviderScope(child: MoohamedMarketApp()));
}

class MoohamedMarketApp extends ConsumerWidget {
  const MoohamedMarketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = AppRouter.build(ref);

    return MaterialApp.router(
      title: 'MOOHAMED Market',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
      localizationsDelegates: const [],
    );
  }
}