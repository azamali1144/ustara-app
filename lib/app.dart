import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
    return MaterialApp(
      title: 'USTARA Barber Co.',
      debugShowCheckedModeBanner: false,
      theme: ustaraTheme(urdu: lang == 'ur'),
      locale: Locale(lang),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: L10n.localizationsDelegates,
      builder: (context, child) => Column(
        children: [
          if (isDemo && user != null) const SafeArea(bottom: false, child: DemoBanner()),
          Expanded(child: child!),
        ],
      ),
      home: session.isLoading && user == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : switch (user?.role) {
              null => const SignInScreen(),
              Role.customer => const CustomerShell(),
              Role.barber => const BarberShell(),
              Role.partner => const PartnerShell(),
              Role.admin => const AdminShell(),
            },
    );
  }
}
