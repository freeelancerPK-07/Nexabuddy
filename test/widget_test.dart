import 'package:buddy/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Onboarding flow navigates across all 3 screens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NexaBuddyApp());
    await tester.pump(const Duration(milliseconds: 1300));

    // Screen 1: Launch Screen
    expect(find.text('Your Focus'), findsOneWidget);
    expect(find.text('Protected'), findsOneWidget);
    expect(find.text("Let's Go"), findsOneWidget);

    // Navigate to Screen 2: Connect Device
    await tester.tap(find.text("Let's Go"));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Connect Device'), findsOneWidget);
    expect(find.text('Scan QR Code'), findsOneWidget);
    expect(find.text('Connect Bluetooth'), findsOneWidget);

    // Navigate to Screen 3: Permission Screen
    await tester.tap(find.text('Connect Bluetooth'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('Permissions Required'), findsOneWidget);
    expect(find.text('Deny'), findsOneWidget);
    expect(find.text('Allow'), findsOneWidget);

    // Tap Allow -> Go to Home -> MainShell
    await tester.tap(find.text('Allow'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Bluetooth Enabled!'), findsOneWidget);

    await tester.tap(find.text('Go to Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 480));

    expect(find.text("Today's Progress"), findsOneWidget);
    expect(find.text('Focus Modes'), findsOneWidget);

    // Switch to Session tab
    await tester.tap(find.text('Session'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Focus Session'), findsOneWidget);
    expect(find.text('Focus Window · Strict Mode'), findsOneWidget);
  });
}
