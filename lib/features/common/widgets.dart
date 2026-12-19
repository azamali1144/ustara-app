import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_overrides.dart';
import '../../theme/ustara_theme.dart';
import '../../domain/models.dart';

extension L10nX on BuildContext {
  /// The app's words, with the owner's own wording from Backoffice where set.
  L10n get l10n {
    final base = L10n.of(this);
    final o = dependOnInheritedWidgetOfExactType<TextOverrides>()?.texts;
    return o == null || o.isEmpty ? base : L10nWithOverrides(base, o);
  }

  String get lang => Localizations.localeOf(this).languageCode;
}

String formatTime(BuildContext context, DateTime t) => formatTimeIn(context.lang, t);

/// "2:57 PM", or in Urdu "2:57 دوپہر": time-of-day words read easier than AM/PM.
String formatTimeIn(String lang, DateTime t) {
  if (lang != 'ur') return DateFormat.jm(lang).format(t);
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final part = t.hour < 4
      ? 'رات'
      : t.hour < 12
      ? 'صبح'
      : t.hour < 16
      ? 'دوپہر'
      : t.hour < 19
      ? 'شام'
      : 'رات';
  return '$h:${t.minute.toString().padLeft(2, '0')} $part';
}

/// Carries the owner's own texts (Backoffice > Texts) for the current language.
class TextOverrides extends InheritedWidget {
  const TextOverrides({super.key, required this.texts, required super.child});
  final Map<String, String> texts;

  @override
  bool updateShouldNotify(TextOverrides old) => old.texts != texts;
}

/// The owner's logo from Backoffice, or [fallback] when none is set.
class BrandLogo extends ConsumerWidget {
  const BrandLogo({super.key, this.size = 96, this.fallback});
  final double size;
  final Widget? fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = Avatar.imageFor(ref.watch(appConfigProvider).logoUrl);
    if (image == null) return fallback ?? const SizedBox.shrink();
    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 5),
      child: Image(
        image: image,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// "You are working as Bilal": shown while the owner acts for someone.
class ActingBanner extends ConsumerWidget {
  const ActingBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backend = ref.watch(backendProvider);
    ref.watch(sessionProvider);
    final who = backend.actingAs;
    if (who == null) return const SizedBox.shrink();
    final l = context.l10n;
    return Material(
      color: UstaraColors.danger,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              const Icon(Icons.supervisor_account, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l.boActingAs(who.name, roleLabel(context, who.role)),
                  style: const TextStyle(color: Colors.white, fontSize: 13, decoration: TextDecoration.none),
                ),
              ),
              TextButton(
                key: const Key('stop-acting'),
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => backend.actAs(null),
                child: Text(l.boBackToOwner),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String roleLabel(BuildContext context, Role role) {
  final l = context.l10n;
  return switch (role) {
    Role.customer => l.boRoleCustomer,
    Role.barber => l.boRoleBarber,
    Role.partner => l.boRolePartner,
    Role.admin => l.boRoleOwner,
  };
}

/// Shows loading and error states for an [AsyncValue] with one line.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.builder});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) => value.when(
    data: builder,
    loading: () => const Center(
      child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
    ),
    error: (e, _) => Center(
      child: Padding(padding: const EdgeInsets.all(24), child: Text('$e')),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: UstaraColors.brass)),
        ),
        ?trailing,
      ],
    ),
  );
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.icon});
  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[Icon(icon, size: 16, color: UstaraColors.ivoryMuted), const SizedBox(width: 6)],
              Flexible(
                child: Text(label, style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class StatGrid extends StatelessWidget {
  const StatGrid({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = (c.maxWidth - 10) / 2;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [for (final ch in children) SizedBox(width: w, child: ch)],
      );
    },
  );
}

class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: Text(text, style: TextStyle(color: UstaraColors.ivoryMuted)),
    ),
  );
}

/// Runs a backend call, shows errors as a snackbar, and returns success.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (success != null) messenger.showSnackBar(SnackBar(content: Text(success)));
    return true;
  } on BackendException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(e.message), backgroundColor: UstaraColors.danger));
    return false;
  }
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.radius = 22, this.photoUrl});
  final String name;
  final double radius;

  /// A web address, or a data: URI in demo mode. Falls back to the initial.
  final String? photoUrl;

  static ImageProvider? imageFor(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('data:')) {
      final comma = url.indexOf(',');
      return comma < 0 ? null : MemoryImage(base64Decode(url.substring(comma + 1)));
    }
    return NetworkImage(url);
  }

  @override
  Widget build(BuildContext context) {
    final image = imageFor(photoUrl);
    return CircleAvatar(
      radius: radius,
      backgroundColor: UstaraColors.darkBrass,
      foregroundColor: UstaraColors.ivory,
      backgroundImage: image,
      onBackgroundImageError: image == null ? null : (_, _) {},
      child: image != null
          ? null
          : Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(), style: TextStyle(fontSize: radius * 0.8)),
    );
  }
}

/// Bottom-tab scaffold shared by every role. [screens] names each tab so
/// the voice agent knows what is on screen and can open another tab.
class RoleShell extends ConsumerStatefulWidget {
  const RoleShell({
    super.key,
    required this.tabs,
    this.floatingAction,
    this.title,
    this.screens = const [],
    this.hiddenScreens = const {},
  });
  final List<(IconData, String, Widget)> tabs;

  /// Tabs the owner turned off in Backoffice.
  final Set<String> hiddenScreens;
  final Widget? floatingAction;
  final String? title;
  final List<String> screens;

  @override
  ConsumerState<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends ConsumerState<RoleShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _report();
  }

  void _report() {
    if (widget.screens.length <= _index) return;
    final name = widget.screens[_index];
    Future.microtask(() {
      if (mounted) ref.read(currentScreenProvider.notifier).set(name);
    });
  }

  void _select(int i) {
    setState(() => _index = i);
    _report();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(navRequestProvider, (_, req) {
      final i = req == null ? -1 : widget.screens.indexOf(req.screen);
      if (i >= 0 && !widget.hiddenScreens.contains(req!.screen)) _select(i);
    });
    final hidden = <int>{
      for (var i = 0; i < widget.screens.length; i++)
        if (widget.hiddenScreens.contains(widget.screens[i])) i,
    };
    final visible = [
      for (var i = 0; i < widget.tabs.length; i++)
        if (!hidden.contains(i)) i,
    ];
    if (!visible.contains(_index) && visible.isNotEmpty) {
      _index = visible.first;
      _report();
    }
    final appBar = AppBar(
      title: Row(
        children: [
          const BrandLogo(size: 30),
          if (ref.watch(appConfigProvider).logoUrl != null) const SizedBox(width: 10),
          Flexible(child: Text(widget.title ?? context.l10n.appName, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
    final body = IndexedStack(index: _index, children: [for (final t in widget.tabs) t.$3]);
    final selected = visible.indexOf(_index).clamp(0, visible.length - 1);
    return LayoutBuilder(
      builder: (context, box) {
        // Laptop and tablet (the web portal): menu on the side, content centred.
        if (box.maxWidth >= wideLayoutWidth) {
          return Scaffold(
            appBar: appBar,
            body: Row(
              children: [
                NavigationRail(
                  key: const Key('side-nav'),
                  extended: box.maxWidth >= 1200,
                  selectedIndex: selected,
                  onDestinationSelected: (i) => _select(visible[i]),
                  labelType: box.maxWidth >= 1200 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                  destinations: [
                    for (final i in visible)
                      NavigationRailDestination(icon: Icon(widget.tabs[i].$1), label: Text(widget.tabs[i].$2)),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 960), child: body),
                  ),
                ),
              ],
            ),
            floatingActionButton: widget.floatingAction,
          );
        }
        return Scaffold(
          appBar: appBar,
          body: body,
          floatingActionButton: widget.floatingAction,
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          bottomNavigationBar: NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: (i) => _select(visible[i]),
            destinations: [
              for (final i in visible) NavigationDestination(icon: Icon(widget.tabs[i].$1), label: widget.tabs[i].$2),
            ],
          ),
        );
      },
    );
  }
}

/// Screens at least this wide get the side menu (web portal on a laptop).
const wideLayoutWidth = 840.0;

class DemoBanner extends ConsumerWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    width: double.infinity,
    color: UstaraColors.darkBrass,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    child: Text(
      context.l10n.demoMode,
      style: TextStyle(
        fontSize: 12,
        color: UstaraColors.ivory,
        fontFamily: context.lang == 'ur' ? 'NotoNastaliqUrdu' : 'Inter',
        decoration: TextDecoration.none,
      ),
    ),
  );
}

/// Payment method as shown to people (never the code name).
String paymentLabel(BuildContext context, PaymentMethod m) {
  final l = context.l10n;
  return switch (m) {
    PaymentMethod.cash => l.payCash,
    PaymentMethod.jazzCash => l.payJazzCash,
    PaymentMethod.easypaisa => l.payEasypaisa,
    PaymentMethod.raast => l.payRaast,
    PaymentMethod.card => l.payCard,
  };
}

/// Phone number box: no country code to type, numbers always left to right.
class PhoneField extends StatelessWidget {
  const PhoneField({super.key, required this.controller, this.label, this.fieldKey});
  final TextEditingController controller;
  final String? label;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) => TextField(
    key: fieldKey,
    controller: controller,
    keyboardType: TextInputType.phone,
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      labelText: label ?? context.l10n.phoneNumber,
      hintText: '0300 1234567',
      hintTextDirection: TextDirection.ltr,
      prefixIcon: const Icon(Icons.phone_outlined),
    ),
  );
}
