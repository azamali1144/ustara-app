import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ustara/app.dart';
import 'package:ustara/data/demo_backend.dart';
import 'package:ustara/data/providers.dart';
import 'package:ustara/domain/models.dart';
import 'package:ustara/domain/team.dart';
import 'package:ustara/domain/voice_action.dart';
import 'package:ustara/features/common/voice.dart';
import 'package:ustara/features/common/voice_io.dart';

import 'fake_voice.dart';

const services = [
  Service(id: 'haircut', nameEn: 'Haircut', nameUr: 'ہیئر کٹ', price: 800, minutes: 30),
  Service(id: 'fade', nameEn: 'Fade', nameUr: 'فیڈ', price: 1000, minutes: 40),
  Service(id: 'beard', nameEn: 'Beard trim', nameUr: 'داڑھی', price: 400, minutes: 15),
  Service(id: 'shave', nameEn: 'Straight-razor shave', nameUr: 'شیو', price: 500, minutes: 20),
  Service(id: 'kids', nameEn: 'Kids cut', nameUr: 'بچوں کا کٹ', price: 600, minutes: 25),
];
const barbers = [
  Barber(id: 'ali', name: 'Ali', chair: 1),
  Barber(id: 'bilal', name: 'Bilal', chair: 2),
  Barber(id: 'usman', name: 'Usman', chair: 3),
];

VoiceAction parse(String t, Role role, {String screen = ''}) => parseVoiceText(
  t,
  services: services,
  barbers: barbers,
  context: VoiceContext(role: role, screen: screen),
);

void main() {
  group('voice words', () {
    test('spoken Urdu numbers and Urdu digits', () {
      expect(voiceAmounts('chaudah sau cash'), [1400]);
      expect(voiceAmounts('چودہ سو کیش'), [1400]);
      expect(voiceAmounts('ڈیڑھ ہزار'), [1500]);
      expect(voiceAmounts('do hazar paanch sau'), [2500]);
      expect(voiceAmounts('۱۲۰۰ روپے'), [1200]);
      expect(voiceAmounts('de do'), isEmpty);
    });

    test('names in Urdu script match English names', () {
      expect(nameMentioned('Bilal Ahmed', 'بلال کا فیڈ ہو گیا'), isTrue);
      expect(nameMentioned('Ali', 'Bilal ka fade'), isFalse);
      expect(nameMentioned('Ali', 'ali ke paas'), isTrue);
    });

    test('yes and no', () {
      expect(parseYesNo('haan ji'), isTrue);
      expect(parseYesNo('ہاں'), isTrue);
      expect(parseYesNo('ji nahi'), isFalse);
      expect(parseYesNo('نہیں'), isFalse);
      expect(parseYesNo('fade'), isNull);
    });

    test('every example chip is understood for its role', () {
      for (final role in Role.values) {
        for (final lang in ['en', 'ur']) {
          for (final e in examplesFor(role, lang)) {
            final a = parse(e, role);
            expect(a.intent, isNot(VoiceIntent.unknown), reason: '$role $lang: $e');
            expect(roleMayUse(role, a.intent), isTrue, reason: '$role $lang: $e -> ${a.intent}');
          }
        }
      }
    });

    test('Urdu script: complete with amount, method and services', () {
      final a = parse('بلال کا فیڈ اور داڑھی ہو گئی، چودہ سو جاز کیش', Role.barber);
      expect(a.intent, VoiceIntent.completeService);
      expect(a.customerName, 'Bilal');
      expect(a.serviceIds, ['fade', 'beard']);
      expect(a.amount, 1400);
      expect(a.method, PaymentMethod.jazzCash);
    });

    test('attendance and breaks', () {
      expect(parse('Main aa gaya', Role.barber).intent, VoiceIntent.checkIn);
      expect(parse('گھر جا رہا ہوں', Role.partner).intent, VoiceIntent.checkOut);
      expect(parse('نماز کا وقفہ', Role.barber).intent, VoiceIntent.startBreak);
      expect(parse('break khatam', Role.barber).intent, VoiceIntent.endBreak);
      expect(parse('چائے کا خرچہ تین سو', Role.partner).intent, VoiceIntent.recordExpense);
    });

    test('screen and role change the meaning', () {
      expect(parse('Fade aur beard', Role.partner, screen: 'counter').intent, VoiceIntent.addWalkIn);
      expect(parse('Line mein kitne log hain?', Role.customer).intent, VoiceIntent.queueStatus);
      expect(parse('Mujhe line mein laga do', Role.customer).intent, VoiceIntent.joinQueue);
      final nav = parse('Cash kholo', Role.partner);
      expect(nav.intent, VoiceIntent.navigate);
      expect(nav.target, 'cash');
      expect(parse('Rewards kholo', Role.barber).target, isNull);
      expect(parse('sign out', Role.barber).intent, VoiceIntent.signOut);
      expect(parse('اردو میں کرو', Role.admin).language, 'ur');
    });

    test('move a client to another barber', () {
      final a = parse('Zain ko Ali ke paas shift karo', Role.partner);
      expect(a.intent, VoiceIntent.moveBooking);
      expect(a.customerName, 'Zain');
      expect(a.toBarberName, 'Ali');
    });
  });

  group('voice agent in the app', () {
    final now = DateTime(2027, 1, 10, 15, 2);
    late FakeVoiceIO io;

    Future<DemoBackend> pumpApp(WidgetTester tester, String role) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final backend = DemoBackend(clock: () => now);
      io = FakeVoiceIO();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            backendProvider.overrideWithValue(backend),
            clockProvider.overrideWithValue(() => now),
            voiceIoProvider.overrideWithValue(io),
          ],
          child: const UstaraApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('demo-$role')));
      await tester.pumpAndSettle();
      return backend;
    }

    Future<void> say(WidgetTester tester, String text) async {
      if (find.byKey(const Key('voice-text')).evaluate().isEmpty) {
        await tester.tap(find.byKey(const Key('voice-fab')));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byKey(const Key('voice-text')), text);
      await tester.tap(find.byKey(const Key('voice-send')));
      await tester.pumpAndSettle();
    }

    Future<void> confirm(WidgetTester tester) async {
      await tester.ensureVisible(find.byKey(const Key('voice-confirm')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voice-confirm')));
      await tester.pumpAndSettle();
    }

    testWidgets('barber marks in by voice and the owner sees it', (tester) async {
      final backend = await pumpApp(tester, 'barber');
      await say(tester, 'Main aa gaya');
      await confirm(tester);
      expect(io.spoken.last, isNotEmpty);
      backend.debugSignInAs('a1');
      final log = await backend.watchActivity(now).first;
      expect(log.any((e) => e.kind == ActivityKind.checkIn && e.actorName == 'Ali'), isTrue);
    });

    testWidgets('partner adds a walk-in by voice', (tester) async {
      final backend = await pumpApp(tester, 'partner');
      final before = (await backend.watchBookingsForDay(now).first).length;
      await say(tester, 'Naya customer Talha, fade');
      expect(find.byKey(const Key('voice-confirm')), findsOneWidget);
      await confirm(tester);
      final after = await backend.watchBookingsForDay(now).first;
      expect(after.length, before + 1);
      expect(after.any((b) => b.customerName == 'Talha' && b.serviceIds.contains('fade')), isTrue);
    });

    testWidgets('owner opens Team by voice and asks the shop', (tester) async {
      await pumpApp(tester, 'admin');
      await say(tester, 'Team kholo');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
      expect(container.read(currentScreenProvider), 'team');
      await say(tester, 'Sab se zyada repeat customers kis ke hain?');
      expect(find.byKey(const Key('voice-answer')), findsOneWidget);
    });

    testWidgets('customer asks for the queue and signs out by voice', (tester) async {
      await pumpApp(tester, 'customer');
      await say(tester, 'Line mein kitne log hain?');
      expect(find.byKey(const Key('voice-answer')), findsOneWidget);
      await say(tester, 'sign out');
      await confirm(tester);
      expect(find.byKey(const Key('demo-customer')), findsOneWidget);
    });

    testWidgets('typed text that is not understood shows examples', (tester) async {
      await pumpApp(tester, 'barber');
      await say(tester, 'asdf qwerty');
      expect(find.byKey(const Key('voice-answer')), findsOneWidget);
    });
  });
}
