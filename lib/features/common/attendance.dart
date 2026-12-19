import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../theme/ustara_theme.dart';
import 'widgets.dart';

/// Tells the server "this person's phone is in use" when a barber or partner
/// opens the app or comes back to it, at most every 10 minutes. The first
/// and last of these are the day's arrival and leaving, with no taps needed.
class PresencePinger extends ConsumerStatefulWidget {
  const PresencePinger({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<PresencePinger> createState() => _PresencePingerState();
}

class _PresencePingerState extends ConsumerState<PresencePinger> {
  late final AppLifecycleListener _life;
  DateTime? _last;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _ping);
    SchedulerBinding.instance.addPostFrameCallback((_) => _ping());
  }

  void _ping() {
    // The owner looking at a barber's screens is not the barber at the shop.
    if (ref.read(backendProvider).actingAs != null) return;
    final now = DateTime.now();
    if (_last != null && now.difference(_last!).inMinutes < 10) return;
    _last = now;
    ref.read(backendProvider).presence('seen').catchError((_) {});
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Big "I'm in" / "I'm leaving" card for barbers and the partner.
class AttendanceCard extends ConsumerWidget {
  const AttendanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final me = ref.watch(sessionProvider).value;
    if (me == null || (me.role != Role.barber && me.role != Role.partner)) return const SizedBox.shrink();
    final a = ref.watch(myAttendanceProvider).value;
    final arrived = a?.checkedIn ?? a?.firstSeen;
    final gone = a?.checkedOut != null;
    final backend = ref.read(backendProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.attendanceToday, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: UstaraColors.brass)),
            const SizedBox(height: 6),
            Text(
              arrived == null
                  ? l.notCheckedIn
                  : gone
                  ? l.leftAt(formatTime(context, a!.checkedOut!))
                  : l.inSince(formatTime(context, arrived)),
              style: const TextStyle(fontSize: 17),
            ),
            const SizedBox(height: 12),
            if (arrived == null || gone)
              FilledButton.icon(
                key: const Key('check-in'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                icon: const Icon(Icons.login, size: 28),
                label: Text(l.imIn, style: const TextStyle(fontSize: 18)),
                onPressed: () => runAction(context, () => backend.presence('checkIn'), success: l.saved),
              )
            else
              OutlinedButton.icon(
                key: const Key('check-out'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                icon: const Icon(Icons.logout, size: 28),
                label: Text(l.imLeaving, style: const TextStyle(fontSize: 18)),
                onPressed: () => runAction(context, () => backend.presence('checkOut'), success: l.saved),
              ),
            const SizedBox(height: 6),
            Text(l.attendanceAuto, style: TextStyle(color: UstaraColors.ivoryMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
