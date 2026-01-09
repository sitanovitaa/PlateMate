import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:platemate/constants/app_theme.dart';
import 'package:platemate/services/supabase_config.dart';
import 'package:platemate/services/revenuecat_service.dart';
import 'package:platemate/router/router.dart';
import 'package:platemate/providers/locale_provider.dart';
import 'package:platemate/l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseConfig.initialize();
  // await RevenueCatService.instance.initialize(); // Temporarily disabled
  
  runApp(
    const ProviderScope(
      child: PlateMateApp(),
    ),
  );
}

class PlateMateApp extends ConsumerWidget {
  const PlateMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
    );
  }
}
