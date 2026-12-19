import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/backend.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/ustara_theme.dart';
import '../../domain/models.dart';

extension L10nX on BuildContext {
  L10n get l10n => L10n.of(this);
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
                child: Text(label, style: const TextStyle(color: UstaraColors.ivoryMuted, fontSize: 13)),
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
      child: Text(text, style: const TextStyle(color: UstaraColors.ivoryMuted)),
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
  const RoleShell({super.key, required this.tabs, this.floatingAction, this.title, this.screens = const []});
  final List<(IconData, String, Widget)> tabs;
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
      if (i >= 0) _select(i);
    });
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? context.l10n.appName)),
      body: IndexedStack(index: _index, children: [for (final t in widget.tabs) t.$3]),
      floatingActionButton: widget.floatingAction,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [for (final t in widget.tabs) NavigationDestination(icon: Icon(t.$1), label: t.$2)],
      ),
    );
  }
}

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
