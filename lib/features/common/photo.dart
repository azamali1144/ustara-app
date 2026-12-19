import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import 'widgets.dart';

/// Large profile picture with a camera badge: tap to take or pick a photo.
class ProfilePhoto extends ConsumerWidget {
  const ProfilePhoto({super.key, required this.user, this.radius = 44});
  final AppUser user;
  final double radius;

  Future<void> _choose(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final source = await showModalBottomSheet<ImageSource?>(
      context: context,
      backgroundColor: UstaraColors.charcoalRaised,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, size: 32),
              title: Text(l.takePhoto, style: const TextStyle(fontSize: 18)),
              onTap: () => Navigator.pop(c, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, size: 32),
              title: Text(l.choosePhoto, style: const TextStyle(fontSize: 18)),
              onTap: () => Navigator.pop(c, ImageSource.gallery),
            ),
            if (user.photoUrl != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, size: 32, color: UstaraColors.danger),
                title: Text(l.removePhoto, style: const TextStyle(fontSize: 18)),
                onTap: () async {
                  Navigator.pop(c);
                  await runAction(context, () => ref.read(backendProvider).setPhoto(null));
                },
              ),
          ],
        ),
      ),
    );
    if (source == null) return;
    // Small square JPEG: quick to upload on mobile data, enough for a face.
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
      preferredCameraDevice: CameraDevice.front,
    );
    if (file == null || !context.mounted) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    await runAction(context, () => ref.read(backendProvider).setPhoto(bytes), success: l.saved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    label: context.l10n.changePhoto,
    child: InkWell(
      key: const Key('profile-photo'),
      customBorder: const CircleBorder(),
      onTap: () => _choose(context, ref),
      child: Stack(
        children: [
          Avatar(user.name, radius: radius, photoUrl: user.photoUrl),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(color: UstaraColors.brass, shape: BoxShape.circle),
              child: const Icon(Icons.photo_camera, size: 18, color: UstaraColors.charcoal),
            ),
          ),
        ],
      ),
    ),
  );
}
