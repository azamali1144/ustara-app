import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../config.dart';
import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import '../../domain/phone.dart';
import '../common/widgets.dart';

/// Phone number and one-time code; no password, no long form. In demo mode
/// the person picks which role to try instead.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _phone = TextEditingController();
  final _name = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final backend = ref.watch(backendProvider);
    final lang = ref.watch(localeProvider);
    final side = ((MediaQuery.sizeOf(context).width - 460) / 2).clamp(24.0, double.infinity);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: side, vertical: 24),
          children: [
            const SizedBox(height: 32),
            const Center(child: BrandLogo(size: 96, fallback: _Badge())),
            const SizedBox(height: 16),
            Text(l.appName, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge),
            Text(
              l.brandSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(letterSpacing: 4),
            ),
            const SizedBox(height: 4),
            Text(
              l.tagline,
              textAlign: TextAlign.center,
              style: TextStyle(color: UstaraColors.ivoryMuted),
            ),
            const SizedBox(height: 32),
            Text(l.chooseLanguage, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Center(
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ur', label: Text('اردو')),
                ],
                selected: {lang},
                onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
              ),
            ),
            const SizedBox(height: 32),
            if (backend.isDemo) ...[
              Text(
                l.demoMode,
                textAlign: TextAlign.center,
                style: TextStyle(color: UstaraColors.brass),
              ),
              const SizedBox(height: 16),
              Text(l.tryAs, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              for (final (role, label, icon) in [
                (Role.customer, l.roleCustomer, Icons.person),
                if (!AppConfig.webPortal) (Role.barber, l.roleBarber, Icons.content_cut),
                if (!AppConfig.webPortal) (Role.partner, l.rolePartner, Icons.storefront),
                (Role.admin, l.roleAdmin, Icons.insights),
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton.icon(
                    key: Key('demo-${role.name}'),
                    icon: Icon(icon),
                    label: Text(label),
                    onPressed: () async {
                      await backend.demoSignIn(role);
                      await backend.updateProfile(language: lang);
                    },
                  ),
                ),
            ] else ...[
              TextField(
                controller: _name,
                decoration: InputDecoration(labelText: l.yourName),
              ),
              const SizedBox(height: 12),
              PhoneField(controller: _phone),
              const SizedBox(height: 12),
              if (_codeSent) ...[
                TextField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(labelText: l.enterCode),
                ),
                FilledButton(
                  onPressed: () => runAction(context, () async {
                    await backend.verifyOtp(_code.text.trim(), name: _name.text.trim());
                    await backend.updateProfile(language: lang);
                  }),
                  child: Text(l.verify),
                ),
              ] else
                FilledButton(
                  onPressed: () async {
                    final ok = await runAction(
                      context,
                      () => backend.requestOtp(normalizePkPhone(_phone.text) ?? _phone.text),
                    );
                    if (ok) setState(() => _codeSent = true);
                  },
                  child: Text(l.sendCode),
                ),
            ],
            if (AppConfig.webPortal) ...[
              const SizedBox(height: 24),
              Text(
                l.webPortalNote,
                textAlign: TextAlign.center,
                style: TextStyle(color: UstaraColors.ivoryMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: UstaraColors.brass, width: 2),
      ),
      child: Icon(Icons.content_cut, color: UstaraColors.brass, size: 44),
    ),
  );
}
