import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/env.dart';
import 'core/providers/core_providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/liquid_background.dart';
import 'features/app_config/presentation/providers/app_config_providers.dart';
import 'features/app_config/presentation/widgets/app_gate.dart';
import 'features/notifications/presentation/push_messages.dart';
import 'features/settings/presentation/settings_providers.dart';
import 'l10n/gen/app_localizations.dart';

class InvestorApp extends ConsumerWidget {
  const InvestorApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spec = ref.watch(activeThemeProvider.select((t) => t.spec));
    final remoteFonts = ref.watch(remoteFontsEnabledProvider);
    final language = ref.watch(languageChoiceProvider);

    return MaterialApp.router(
      title: Env.appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerConfig: ref.watch(routerProvider),
      theme: AppTheme.light(spec, remoteFonts: remoteFonts),
      darkTheme: AppTheme.dark(spec, remoteFonts: remoteFonts),
      themeMode: ref.watch(themeModeChoiceProvider) ?? AppTheme.mode(spec),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: language == null ? null : Locale(language),
      builder: (context, child) {
        // Every screen floats over the drifting liquid-bubble ground.
        final gated = LiquidBackground(
          child: PushMessages(
            child: AppGate(child: child ?? const SizedBox.shrink()),
          ),
        );
        if (Env.isProduction) return gated;
        // Dev and staging builds say so in the corner, so a screenshot of
        // the wrong one is caught before it reaches a bug report.
        return Banner(
          message: Env.flavor.name.toUpperCase(),
          location: BannerLocation.topEnd,
          child: gated,
        );
      },
    );
  }
}
