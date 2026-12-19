import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/app_config.dart';
import '../../theme/ustara_theme.dart';
import '../common/photo.dart';
import '../common/widgets.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Owner > Me: the owner's own profile and the shop's website profile. The
/// same screens open in the app and in the web portal.
class OwnerProfileCard extends ConsumerWidget {
  const OwnerProfileCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value;
    Widget tile(String key, Widget leading, String title, String subtitle, Widget page) => ListTile(
      key: Key(key),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: leading,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)),
    );
    return Card(
      child: Column(
        children: [
          tile(
            'open-my-profile',
            Avatar(me?.name ?? '', radius: 18, photoUrl: me?.photoUrl),
            l.myProfile,
            me?.email.isNotEmpty == true ? '${me!.name} · ${me.email}' : l.myProfileSub,
            const OwnerProfilePage(),
          ),
          const Divider(height: 1),
          tile(
            'open-site-profile',
            Icon(Icons.language, color: UstaraColors.brass, size: 30),
            l.siteProfile,
            l.siteProfileSub,
            const SiteProfilePage(),
          ),
        ],
      ),
    );
  }
}

class OwnerProfilePage extends ConsumerStatefulWidget {
  const OwnerProfilePage({super.key});

  @override
  ConsumerState<OwnerProfilePage> createState() => _OwnerProfilePageState();
}

class _OwnerProfilePageState extends ConsumerState<OwnerProfilePage> {
  late final _name = TextEditingController(text: ref.read(sessionProvider).value?.name ?? '');
  late final _email = TextEditingController(text: ref.read(sessionProvider).value?.email ?? '');
  late final _about = TextEditingController(text: ref.read(sessionProvider).value?.about ?? '');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _about.dispose();
    super.dispose();
  }

  bool _emailOk() => _email.text.trim().isEmpty || _emailPattern.hasMatch(_email.text.trim());

  Future<void> _save() async {
    final l = context.l10n;
    if (!_emailOk()) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.emailInvalid)));
      return;
    }
    await runAction(
      context,
      () => ref
          .read(backendProvider)
          .updateProfile(name: _name.text.trim(), email: _email.text.trim(), about: _about.text.trim()),
      success: l.saved,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value;
    final backend = ref.read(backendProvider);
    if (me == null) return const Scaffold();
    return Scaffold(
      appBar: AppBar(title: Text(l.myProfile)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(child: ProfilePhoto(user: me, radius: 52)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  me.phone,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(color: UstaraColors.ivoryMuted),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                key: const Key('owner-name'),
                controller: _name,
                decoration: InputDecoration(labelText: l.yourName, prefixIcon: const Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('owner-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l.emailLabel,
                  hintText: l.emailHint,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('owner-about'),
                controller: _about,
                maxLines: 3,
                decoration: InputDecoration(labelText: l.aboutMe, prefixIcon: const Icon(Icons.notes)),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ur', label: Text('اردو')),
                ],
                selected: {me.language},
                onSelectionChanged: (s) => backend.updateProfile(language: s.first),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('owner-save'),
                icon: const Icon(Icons.check),
                label: Text(l.save),
                onPressed: _save,
              ),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const Key('daily-report'),
                      secondary: Icon(Icons.mark_email_read_outlined, color: UstaraColors.brass),
                      title: Text(l.dailyReportTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l.dailyReportSub),
                      value: me.dailyReport,
                      onChanged: (v) => runAction(context, () => backend.updateProfile(dailyReport: v)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: OutlinedButton.icon(
                        key: const Key('send-report'),
                        icon: const Icon(Icons.send_outlined),
                        label: Text(l.sendReportNow),
                        onPressed: () async {
                          // Save a newly typed email first so the report has somewhere to go.
                          if (_email.text.trim() != me.email) {
                            if (!_emailOk()) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.emailInvalid)));
                              return;
                            }
                            await backend.updateProfile(email: _email.text.trim());
                          }
                          if (!context.mounted) return;
                          await runAction(context, backend.sendReportNow, success: l.reportSent);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(icon: const Icon(Icons.logout), label: Text(l.signOut), onPressed: backend.signOut),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the public website shows about the shop.
class SiteProfilePage extends ConsumerStatefulWidget {
  const SiteProfilePage({super.key});

  @override
  ConsumerState<SiteProfilePage> createState() => _SiteProfilePageState();
}

class _SiteProfilePageState extends ConsumerState<SiteProfilePage> {
  late final ShopSite _start = ref.read(appConfigProvider).site;
  late final Map<String, TextEditingController> _c = {
    for (final f in ShopSite.fields) f: TextEditingController(text: _start.value(f)),
  };
  late List<String> _gallery = [..._start.gallery];

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  ShopSite _current() => ShopSite.fromFields({for (final e in _c.entries) e.key: e.value.text}, gallery: _gallery);

  Future<void> _save({String? success}) => runAction(context, () async {
    final backend = ref.read(backendProvider);
    await backend.saveConfig(ref.read(appConfigProvider).copyWith(site: _current()));
  }, success: success ?? context.l10n.saved);

  Future<void> _addPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    await runAction(context, () async {
      final url = await ref.read(backendProvider).uploadSitePhoto(bytes);
      setState(() => _gallery = [..._gallery, url]);
    });
    if (mounted) await _save();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = {
      'aboutEn': l.siteAboutEn,
      'aboutUr': l.siteAboutUr,
      'address': l.siteAddress,
      'directions': l.siteDirections,
      'mapsUrl': l.siteMaps,
      'phone': l.sitePhone,
      'whatsapp': l.siteWhatsapp,
      'instagram': l.siteInstagram,
      'tiktok': l.siteTiktok,
      'facebook': l.siteFacebook,
      'googleReviewUrl': l.siteGoogleReview,
      'offerEn': l.siteOfferEn,
      'offerUr': l.siteOfferUr,
    };
    Widget field(String f, {int lines = 1, bool ltr = false, TextInputType? type}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        key: Key('site-$f'),
        controller: _c[f],
        maxLines: lines,
        keyboardType: type,
        textDirection: ltr ? TextDirection.ltr : (f.endsWith('Ur') ? TextDirection.rtl : null),
        decoration: InputDecoration(labelText: labels[f]),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l.siteProfile),
        actions: [
          IconButton(key: const Key('site-save'), icon: const Icon(Icons.check), tooltip: l.save, onPressed: _save),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionTitle(l.siteSection),
              field('aboutEn', lines: 3),
              field('aboutUr', lines: 3),
              field('address', lines: 2),
              field('directions', lines: 2),
              SectionTitle(l.siteLinks),
              field('phone', ltr: true, type: TextInputType.phone),
              field('whatsapp', ltr: true, type: TextInputType.phone),
              field('mapsUrl', ltr: true, type: TextInputType.url),
              field('instagram', ltr: true, type: TextInputType.url),
              field('tiktok', ltr: true, type: TextInputType.url),
              field('facebook', ltr: true, type: TextInputType.url),
              field('googleReviewUrl', ltr: true, type: TextInputType.url),
              SectionTitle(l.siteOffer),
              field('offerEn', lines: 2),
              field('offerUr', lines: 2),
              SectionTitle(l.siteGallery),
              if (_gallery.isEmpty) EmptyNote(l.siteGalleryEmpty),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final url in _gallery)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image(
                            image: Avatar.imageFor(url)!,
                            width: 110,
                            height: 110,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Container(width: 110, height: 110, color: UstaraColors.charcoalRaised),
                          ),
                        ),
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          child: IconButton.filledTonal(
                            iconSize: 18,
                            tooltip: l.removePhoto,
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              setState(() => _gallery = [..._gallery]..remove(url));
                              _save();
                            },
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('site-add-photo'),
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(l.addPhoto),
                onPressed: _addPhoto,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('site-save-bottom'),
                icon: const Icon(Icons.check),
                label: Text(l.save),
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
