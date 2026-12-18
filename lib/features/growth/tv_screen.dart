import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/models.dart';
import '../../domain/scheduling.dart';
import '../../theme/ustara_theme.dart';
import '../common/widgets.dart';

/// Full-screen board for the shop TV (an Android TV box running this app,
/// signed in as the partner): chairs, queue, wait time and rotating offers.
/// Shows first names only.
class TvScreen extends ConsumerStatefulWidget {
  const TvScreen({super.key});

  @override
  ConsumerState<TvScreen> createState() => _TvScreenState();
}

class _TvScreenState extends ConsumerState<TvScreen> {
  static const _slides = [
    'Fade of the week · book in the USTARA app',
    'Invite a friend: Rs 200 off for both of you',
    'Every 10th cut is free with the stamp card',
    'Hot towel finish on every cut',
  ];
  int _slide = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _timer = Timer.periodic(const Duration(seconds: 8), (_) => setState(() => _slide = (_slide + 1) % _slides.length));
  }

  @override
  void dispose() {
    _timer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  static String _first(String name) => name.split(' ').first;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bookings = ref.watch(todayBookingsProvider).value ?? const <Booking>[];
    final barbers = ref.watch(barbersProvider).value ?? const <Barber>[];
    final now = ref.watch(clockProvider)();
    final queue = queueOrder(bookings);
    final inChair = bookings.where((b) => b.status == BookingStatus.inChair).toList();
    final wait = estimateWaitMinutes(
      position: queue.length,
      queue: queue,
      inChair: inChair,
      activeChairs: barbers.where((b) => !b.onBreak).length,
      now: now,
    );
    return Scaffold(
      body: GestureDetector(
        onLongPress: () => Navigator.of(context).pop(),
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'USTARA',
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(fontFamily: 'Cinzel', color: UstaraColors.brass),
                    ),
                    Text(l.tagline, style: const TextStyle(fontSize: 22, color: UstaraColors.ivoryMuted)),
                    const SizedBox(height: 32),
                    Expanded(
                      child: Row(
                        children: [
                          for (final b in barbers)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(right: 16),
                                child: Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          l.chair(b.chair),
                                          style: const TextStyle(fontSize: 22, color: UstaraColors.brass),
                                        ),
                                        Text(b.name, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 8),
                                        Text(
                                          b.onBreak
                                              ? l.onBreak
                                              : inChair
                                                        .where((x) => x.barberId == b.id)
                                                        .map((x) => _first(x.customerName))
                                                        .firstOrNull ??
                                                    l.free,
                                          style: const TextStyle(fontSize: 24, color: UstaraColors.ivoryMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 600),
                      child: Text(
                        _slides[_slide],
                        key: ValueKey(_slide),
                        style: const TextStyle(fontSize: 30, color: UstaraColors.ivory),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 2,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.tvWait, style: const TextStyle(fontSize: 24, color: UstaraColors.ivoryMuted)),
                        Text(
                          l.minutes(wait),
                          style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w800, color: UstaraColors.brass),
                        ),
                        const Divider(height: 32),
                        Text(l.navQueue, style: const TextStyle(fontSize: 24, color: UstaraColors.ivoryMuted)),
                        for (final (i, q) in queue.take(8).indexed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Text('${i + 1}.  ${_first(q.customerName)}', style: const TextStyle(fontSize: 30)),
                          ),
                        const Spacer(),
                        Text(l.tvScan, style: const TextStyle(fontSize: 20, color: UstaraColors.ivoryMuted)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void openTvScreen(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TvScreen(), fullscreenDialog: true));
