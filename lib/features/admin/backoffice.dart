import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/app_config.dart';
import '../../domain/insights.dart';
import '../../domain/models.dart';
import '../../domain/phone.dart';
import '../../l10n/l10n_overrides.dart';
import '../../theme/ustara_theme.dart';
import '../common/voice.dart';
import '../common/widgets.dart';

/// Saves a change to the owner's settings.
Future<void> _save(BuildContext context, WidgetRef ref, AppConfig Function(AppConfig c) change) =>
    runAction(context, () => ref.read(backendProvider).saveConfig(change(ref.read(appConfigProvider))));

/// Entry card on Owner > Me.
class BackofficeCard extends StatelessWidget {
  const BackofficeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Card(
      child: ListTile(
        key: const Key('open-backoffice'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(Icons.admin_panel_settings, color: UstaraColors.brass, size: 36),
        title: Text(
          l.boTitle,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: UstaraColors.brass),
        ),
        subtitle: Text(l.boSubtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const BackofficeScreen())),
      ),
    );
  }
}

class BackofficeScreen extends StatelessWidget {
  const BackofficeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget item(String key, IconData icon, String title, String subtitle, Widget page) => Card(
      child: ListTile(
        key: Key(key),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Icon(icon, color: UstaraColors.brass, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.boTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          item('bo-act', Icons.supervisor_account, l.boActAs, l.boActAsHelp, const ActAsPage()),
          const SizedBox(height: 10),
          item('bo-features', Icons.toggle_on_outlined, l.boFeatures, l.boFeaturesHelp, const FeaturesPage()),
          const SizedBox(height: 10),
          item('bo-voice', Icons.record_voice_over_outlined, l.boVoice, l.boVoiceHelp, const VoicePhrasesPage()),
          const SizedBox(height: 10),
          item('bo-brand', Icons.palette_outlined, '${l.boBrand} · ${l.boTheme}', l.boBrandName, const BrandPage()),
          const SizedBox(height: 10),
          item('bo-texts', Icons.translate, l.boTexts, l.boTextsHelp, const TextsPage()),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Act as

class ActAsPage extends ConsumerStatefulWidget {
  const ActAsPage({super.key});

  @override
  ConsumerState<ActAsPage> createState() => _ActAsPageState();
}

class _ActAsPageState extends ConsumerState<ActAsPage> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<void> _actAs(AppUser user) async {
    final backend = ref.read(backendProvider);
    Navigator.of(context).popUntil((r) => r.isFirst);
    await backend.actAs(user);
  }

  Future<void> _actAsCustomer(CustomerRecord c) async {
    final u = await ref.read(backendProvider).userById(c.id);
    if (u != null) await _actAs(u);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final staff = ref.watch(staffProvider).value ?? const <AppUser>[];
    final barbers = ref.watch(barberMapProvider);
    final q = _q.text.trim().toLowerCase();
    final customers =
        (ref.watch(customersProvider).value ?? const <CustomerRecord>[])
            .where((c) => q.isEmpty || c.name.toLowerCase().contains(q) || c.phone.contains(q.replaceAll(' ', '')))
            .toList()
          ..sort((a, b) => (b.registeredAt ?? DateTime(2000)).compareTo(a.registeredAt ?? DateTime(2000)));
    return Scaffold(
      appBar: AppBar(title: Text(l.boActAs)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.boActAsHelp, style: TextStyle(color: UstaraColors.ivoryMuted)),
          SectionTitle('${l.boRoleBarber} · ${l.boRolePartner}'),
          Card(
            child: Column(
              children: [
                for (final u in staff)
                  ListTile(
                    key: Key('act-${u.id}'),
                    leading: Avatar(u.name, photoUrl: u.photoUrl ?? barbers[u.barberId]?.photoUrl),
                    title: Text(u.name),
                    subtitle: Text(roleLabel(context, u.role)),
                    trailing: Icon(Icons.login, color: UstaraColors.brass),
                    onTap: () => _actAs(u),
                  ),
              ],
            ),
          ),
          SectionTitle(l.boRoleCustomer),
          TextField(
            key: const Key('act-search'),
            controller: _q,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.boSearchCustomer),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final c in customers.take(30))
                  ListTile(
                    key: Key('act-${c.id}'),
                    leading: Avatar(c.name),
                    title: Text(c.name.isEmpty ? '-' : c.name),
                    subtitle: Text(displayPkPhone(c.phone), textDirection: TextDirection.ltr),
                    trailing: Icon(Icons.login, color: UstaraColors.brass),
                    onTap: () => _actAsCustomer(c),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feature switches

class FeaturesPage extends ConsumerWidget {
  const FeaturesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.boFeatures)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.boFeaturesHelp, style: TextStyle(color: UstaraColors.ivoryMuted)),
          for (final role in [Role.customer, Role.barber, Role.partner, Role.admin]) ...[
            SectionTitle(roleLabel(context, role)),
            Card(
              child: Column(
                children: [
                  for (final f in featureCatalog.where((f) => f.role == role))
                    SwitchListTile(
                      key: Key('feature-${f.key}'),
                      title: Text(f.label(context.lang)),
                      value: config.on(f.key),
                      onChanged: (v) => _save(context, ref, (c) => c.copyWith(features: {...c.features, f.key: v})),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Voice phrases

class VoicePhrasesPage extends ConsumerStatefulWidget {
  const VoicePhrasesPage({super.key});

  @override
  ConsumerState<VoicePhrasesPage> createState() => _VoicePhrasesPageState();
}

class _VoicePhrasesPageState extends ConsumerState<VoicePhrasesPage> {
  Role _role = Role.barber;
  final _en = TextEditingController();
  final _ur = TextEditingController();

  @override
  void dispose() {
    _en.dispose();
    _ur.dispose();
    super.dispose();
  }

  void _add(String lang, TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return;
    final key = '${_role.name}.$lang';
    _save(context, ref, (cfg) {
      final list = [...cfg.phrases(_role, lang)];
      if (!list.contains(text)) list.add(text);
      return cfg.copyWith(voicePhrases: {...cfg.voicePhrases, key: list});
    });
    c.clear();
  }

  void _remove(String lang, String text) {
    final key = '${_role.name}.$lang';
    _save(
      context,
      ref,
      (cfg) => cfg.copyWith(
        voicePhrases: {...cfg.voicePhrases, key: cfg.phrases(_role, lang).where((p) => p != text).toList()},
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider);
    Widget section(String lang, String title, TextEditingController c) {
      final own = config.phrases(_role, lang);
      final builtIn = examplesFor(_role, lang);
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: UstaraColors.brass)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in own)
                    InputChip(
                      key: Key('phrase-$lang-$p'),
                      label: Text(p),
                      onDeleted: () => _remove(lang, p),
                      selected: true,
                      showCheckmark: false,
                    ),
                  if (!config.hideDefaultPhrases.contains(_role.name) || own.isEmpty)
                    for (final p in builtIn)
                      Chip(
                        label: Text(p, style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 12)),
                      ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                key: Key('phrase-input-$lang'),
                controller: c,
                textDirection: lang == 'ur' ? TextDirection.rtl : TextDirection.ltr,
                decoration: InputDecoration(
                  hintText: l.boAddPhrase,
                  suffixIcon: IconButton(
                    key: Key('phrase-add-$lang'),
                    icon: const Icon(Icons.add_circle),
                    onPressed: () => _add(lang, c),
                  ),
                ),
                onSubmitted: (_) => _add(lang, c),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.boVoice)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.boVoiceHelp, style: TextStyle(color: UstaraColors.ivoryMuted)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final r in [Role.customer, Role.barber, Role.partner, Role.admin])
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      key: Key('phrase-role-${r.name}'),
                      label: Text(roleLabel(context, r)),
                      selected: _role == r,
                      onSelected: (_) => setState(() => _role = r),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          section('en', l.boEnglish, _en),
          const SizedBox(height: 12),
          section('ur', l.boUrdu, _ur),
          SwitchListTile(
            title: Text(l.boOnlyMine),
            value: config.hideDefaultPhrases.contains(_role.name),
            onChanged: (v) => _save(
              context,
              ref,
              (c) => c.copyWith(
                hideDefaultPhrases: v
                    ? {...c.hideDefaultPhrases, _role.name}
                    : ({...c.hideDefaultPhrases}..remove(_role.name)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Brand and theme

class BrandPage extends ConsumerStatefulWidget {
  const BrandPage({super.key});

  @override
  ConsumerState<BrandPage> createState() => _BrandPageState();
}

class _BrandPageState extends ConsumerState<BrandPage> {
  static const _keys = ['appName', 'brandSubtitle', 'tagline'];
  late final Map<String, TextEditingController> _c = {
    for (final k in _keys)
      for (final lang in ['en', 'ur'])
        '$lang.$k': TextEditingController(text: ref.read(appConfigProvider).texts[lang]?[k] ?? ''),
  };

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512, maxHeight: 512);
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    await runAction(context, () async {
      final url = await ref.read(backendProvider).uploadLogo(bytes);
      await ref.read(backendProvider).saveConfig(ref.read(appConfigProvider).copyWith(logoUrl: url));
    });
  }

  void _saveTexts() {
    _save(context, ref, (c) {
      final texts = {
        for (final e in c.texts.entries) e.key: {...e.value},
      };
      for (final lang in ['en', 'ur']) {
        final m = texts[lang] ??= {};
        for (final k in _keys) {
          final v = _c['$lang.$k']!.text.trim();
          if (v.isEmpty) {
            m.remove(k);
          } else {
            m[k] = v;
          }
        }
      }
      return c.copyWith(texts: texts);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final config = ref.watch(appConfigProvider);
    final labels = {'appName': l.boBrandName, 'brandSubtitle': l.boUnderName, 'tagline': l.boTagline};
    final themeNames = {
      'brass': l.themeBrass,
      'royal': l.themeRoyal,
      'emerald': l.themeEmerald,
      'crimson': l.themeCrimson,
      'ivory': l.themeIvory,
    };
    return Scaffold(
      appBar: AppBar(title: Text('${l.boBrand} · ${l.boTheme}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  BrandLogo(
                    size: 72,
                    fallback: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: UstaraColors.brass, width: 2),
                      ),
                      child: Icon(Icons.content_cut, color: UstaraColors.brass, size: 32),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          key: const Key('change-logo'),
                          icon: const Icon(Icons.image_outlined),
                          label: Text(l.boChangeLogo),
                          onPressed: _pickLogo,
                        ),
                        if (config.logoUrl != null)
                          TextButton(
                            onPressed: () => _save(context, ref, (c) => c.copyWith(clearLogo: true)),
                            child: Text(l.boRemoveLogo),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SectionTitle(l.boBrand),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final k in _keys) ...[
                    Text(labels[k]!, style: TextStyle(color: UstaraColors.brass)),
                    const SizedBox(height: 6),
                    TextField(
                      key: Key('brand-en-$k'),
                      controller: _c['en.$k'],
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(labelText: l.boEnglish, hintText: l10nDefaults['en']![k]),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: Key('brand-ur-$k'),
                      controller: _c['ur.$k'],
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(labelText: l.boUrdu, hintText: l10nDefaults['ur']![k]),
                    ),
                    const SizedBox(height: 16),
                  ],
                  FilledButton(key: const Key('brand-save'), onPressed: _saveTexts, child: Text(l.save)),
                ],
              ),
            ),
          ),
          SectionTitle(l.boTheme),
          for (final p in ustaraPalettes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                key: Key('theme-${p.id}'),
                borderRadius: BorderRadius.circular(16),
                onTap: () => _save(context, ref, (c) => c.copyWith(theme: p.id)),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: config.theme == p.id ? p.accent : p.line,
                      width: config.theme == p.id ? 3 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      for (final c in [p.accent, p.accentDark, p.raised, p.text])
                        Container(
                          width: 26,
                          height: 26,
                          margin: const EdgeInsetsDirectional.only(end: 6),
                          decoration: BoxDecoration(
                            color: c,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.line),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          themeNames[p.id] ?? p.id,
                          style: TextStyle(color: p.text, fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (config.theme == p.id) Icon(Icons.check_circle, color: p.accent),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Texts

class TextsPage extends ConsumerStatefulWidget {
  const TextsPage({super.key});

  @override
  ConsumerState<TextsPage> createState() => _TextsPageState();
}

class _TextsPageState extends ConsumerState<TextsPage> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _q.text.trim().toLowerCase();
    final all = l10nDefaults['en']!.keys.toList();
    final keys = q.isEmpty
        ? mainTextKeys.where(all.contains).toList()
        : all
              .where(
                (k) =>
                    k.toLowerCase().contains(q) ||
                    l10nDefaults['en']![k]!.toLowerCase().contains(q) ||
                    (l10nDefaults['ur']![k] ?? '').contains(_q.text.trim()),
              )
              .take(60)
              .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.boTexts)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l.boTextsHelp, style: TextStyle(color: UstaraColors.ivoryMuted)),
          const SizedBox(height: 10),
          TextField(
            key: const Key('texts-search'),
            controller: _q,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.boSearchTexts),
            onChanged: (_) => setState(() {}),
          ),
          if (q.isEmpty) SectionTitle(l.boMain),
          const SizedBox(height: 8),
          for (final k in keys) _TextRow(key: ValueKey('text-$k'), textKey: k),
        ],
      ),
    );
  }
}

class _TextRow extends ConsumerStatefulWidget {
  const _TextRow({super.key, required this.textKey});
  final String textKey;

  @override
  ConsumerState<_TextRow> createState() => _TextRowState();
}

class _TextRowState extends ConsumerState<_TextRow> {
  late final _en = TextEditingController(text: ref.read(appConfigProvider).texts['en']?[widget.textKey] ?? '');
  late final _ur = TextEditingController(text: ref.read(appConfigProvider).texts['ur']?[widget.textKey] ?? '');

  @override
  void dispose() {
    _en.dispose();
    _ur.dispose();
    super.dispose();
  }

  void _store({bool reset = false}) {
    if (reset) {
      _en.clear();
      _ur.clear();
    }
    _save(context, ref, (c) {
      final texts = {
        for (final e in c.texts.entries) e.key: {...e.value},
      };
      for (final (lang, ctl) in [('en', _en), ('ur', _ur)]) {
        final m = texts[lang] ??= {};
        if (ctl.text.trim().isEmpty) {
          m.remove(widget.textKey);
        } else {
          m[widget.textKey] = ctl.text.trim();
        }
      }
      return c.copyWith(texts: texts);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final k = widget.textKey;
    final en = l10nDefaults['en']![k] ?? '';
    final ur = l10nDefaults['ur']![k] ?? '';
    final changed = ref.watch(appConfigProvider).texts.values.any((m) => m.containsKey(k));
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        key: Key('text-tile-$k'),
        title: Text(en, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(ur, maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.rtl),
        leading: Icon(changed ? Icons.edit : Icons.edit_outlined, color: changed ? UstaraColors.brass : null),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          TextField(
            key: Key('text-en-$k'),
            controller: _en,
            textDirection: TextDirection.ltr,
            maxLines: null,
            decoration: InputDecoration(labelText: l.boEnglish, hintText: en),
          ),
          const SizedBox(height: 8),
          TextField(
            key: Key('text-ur-$k'),
            controller: _ur,
            textDirection: TextDirection.rtl,
            maxLines: null,
            decoration: InputDecoration(labelText: l.boUrdu, hintText: ur),
          ),
          if (en.contains('{'))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.boBraces, style: TextStyle(fontSize: 12, color: UstaraColors.ivoryMuted)),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton(onPressed: () => _store(reset: true), child: Text(l.boReset)),
              const Spacer(),
              FilledButton(key: Key('text-save-$k'), onPressed: _store, child: Text(l.save)),
            ],
          ),
        ],
      ),
    );
  }
}
