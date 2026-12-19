import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'config.dart';
import 'data/providers.dart';
import 'domain/models.dart';
import 'features/admin/admin_shell.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/barber/barber_shell.dart';
import 'features/common/widgets.dart';
import 'features/customer/customer_shell.dart';
import 'features/partner/partner_shell.dart';
import 'l10n/app_localizations.dart';
import 'theme/ustara_theme.dart';

class UstaraApp extends ConsumerWidget {
  const UstaraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final user = session.value;
    final String lang = user?.language ?? ref.watch(localeProvider);
    final isDemo = ref.watch(backendProvider).isDemo;
    final config = ref.watch(appConfigProvider);
    // The owner's theme from Backoffice; every colour in the app reads it.
    UstaraColors.palette = paletteById(config.theme);
    final texts = config.texts[lang] ?? const <String, String>{};
    return MaterialApp(
      key: ValueKey('theme-${config.theme}'),
      title: texts['appName'] ?? 'USTARA Barber Co.',
      debugShowCheckedModeBanner: false,
      theme: ustaraTheme(urdu: lang == 'ur'),
      locale: Locale(lang),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: L10n.localizationsDelegates,
      builder: (context, child) => TextOverrides(
        texts: texts,
        child: Column(
          children: [
            const ActingBanner(),
            if (isDemo && user != null && ref.read(backendProvider).actingAs == null)
              const SafeArea(bottom: false, child: DemoBanner()),
            Expanded(child: child!),
          ],
        ),
      ),
      home: session.isLoading && user == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : switch (user?.role) {
              null => const SignInScreen(),
              Role.customer => const CustomerShell(),
              // The owner acting as them from Backoffice is still allowed.
              Role.barber ||
              Role.partner when staffBlockedOnWeb(ref.read(backendProvider).actingAs != null) => const WebStaffScreen(),
              Role.barber => const BarberShell(),
              Role.partner => const PartnerShell(),
              Role.admin => const AdminShell(),
            },
    );
  }
}

/// Barbers and the partner use the phone app; the web portal is for
/// customers and the owner (owner's decision, 19 Dec 2026).
bool staffBlockedOnWeb(bool ownerActing) => AppConfig.webPortal && !ownerActing;

class WebStaffScreen extends ConsumerWidget {
  const WebStaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Scaffold(
      key: const Key('web-staff-blocked'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Center(child: BrandLogo(size: 80)),
              const SizedBox(height: 20),
              Text(l.webStaffTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(l.webStaffBody, textAlign: TextAlign.center),
              const SizedBox(height: 20),
              SelectableText(
                AppConfig.apkUrl,
                textAlign: TextAlign.center,
                style: TextStyle(color: UstaraColors.brass),
              ),
              const SizedBox(height: 8),
              Text(
                l.downloadAndroid,
                textAlign: TextAlign.center,
                style: TextStyle(color: UstaraColors.ivoryMuted),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                icon: const Icon(Icons.logout),
                label: Text(l.signOut),
                onPressed: ref.read(backendProvider).signOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
