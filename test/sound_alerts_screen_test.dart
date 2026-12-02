// Widget tests for the Alerts page: the listening button, the six sound
// switches, the sliders, a test alert for every category, the flashing
// alert page, the log and Clear log.

import 'package:flutter/material.dart';
// SystemChannels lets the test listen for the buzz the alert asks for.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/app.dart';

import 'package:final_project/data/alert_store.dart';
import 'package:final_project/data/sound_categories.dart';
import 'package:final_project/models/sound_event.dart';
import 'package:final_project/screens/alerts/alert_overlay_screen.dart';
import 'package:final_project/screens/alerts/sound_alerts_screen.dart';
import 'package:final_project/widgets/sound_meter.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    clearAllStores();
    AlertStore.instance.clearAll();
  });

  testWidgets('the listening button switches the status line', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SoundAlertsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Not listening'), findsOneWidget);
    expect(find.text('Preview'), findsOneWidget);
    expect(
      find.text('Microphone detection comes in a later version.'),
      findsOneWidget,
    );
    expect(find.byType(SoundMeter), findsOneWidget);

    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    expect(find.text('Listening…'), findsOneWidget);
    expect(AlertStore.instance.isListening, isTrue);

    await tester.tap(find.text('Stop listening'));
    await tester.pumpAndSettle();
    expect(find.text('Not listening'), findsOneWidget);
    expect(AlertStore.instance.isListening, isFalse);
  });

  testWidgets('every sound category has a switch that keeps its value', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SoundAlertsScreen()));
    await tester.pumpAndSettle();

    for (SoundCategory category in soundCategories) {
      expect(find.text(category.label), findsWidgets);
      expect(AlertStore.instance.isCategoryEnabled(category.id), isTrue);
    }

    await tester.tap(find.widgetWithText(SwitchListTile, 'Doorbell'));
    await tester.pumpAndSettle();
    expect(AlertStore.instance.isCategoryEnabled('doorbell'), isFalse);
    expect(AlertStore.instance.isCategoryEnabled('siren'), isTrue);
  });

  testWidgets('the sliders and the screen flash switch keep their values', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SoundAlertsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);

    // Dragging the vibration slider to the far right makes it Strong.
    await tester.drag(find.byType(Slider).first, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Strong'), findsOneWidget);
    expect(AlertStore.instance.vibrationStrength, 1.0);

    await tester.drag(find.byType(Slider).last, const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Slow'), findsOneWidget);
    expect(AlertStore.instance.flashSpeed, 0.0);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Screen flash'));
    await tester.pumpAndSettle();
    expect(AlertStore.instance.screenFlashOn, isFalse);
  });

  testWidgets('the flashlight switch is greyed out with a reason', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SoundAlertsScreen()));
    await tester.pumpAndSettle();

    SwitchListTile flashlight = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Flashlight'),
    );
    expect(flashlight.onChanged, isNull);
    expect(find.text('Comes with the sound detection update'), findsOneWidget);
  });

  testWidgets('a test alert for every category opens and logs an alert', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const SoundAlertsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('No sounds yet.'), findsOneWidget);

    int expectedEvents = 0;
    for (SoundCategory category in soundCategories) {
      await chooseTestCategory(tester, category.label);
      await tester.tap(find.text('Test alert').last);
      await tester.pumpAndSettle();

      expect(find.byType(AlertOverlayScreen), findsOneWidget);
      expect(find.text(category.label.toUpperCase()), findsOneWidget);
      expect(find.text('Test alert'), findsOneWidget);

      // The flashing keeps the page busy, so the test steps through a few
      // flashes before closing it.
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expectedEvents = expectedEvents + 1;

      expect(find.byType(AlertOverlayScreen), findsNothing);
      expect(AlertStore.instance.recentEvents.length, expectedEvents);
      expect(AlertStore.instance.recentEvents[0].categoryId, category.id);
      expect(AlertStore.instance.recentEvents[0].isTest, isTrue);
    }

    expect(find.text('No sounds yet.'), findsNothing);
    expect(find.text('Test'), findsWidgets);
  });

  testWidgets('Clear log asks first and then empties the list', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    AlertStore.instance.addEvent(
      SoundEvent(
        categoryId: 'doorbell',
        isTest: true,
        time: DateTime(2026, 5, 4, 9, 5),
      ),
    );
    await tester.pumpWidget(wrapPage(const SoundAlertsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Doorbell'), findsWidgets);
    expect(find.text('09:05'), findsOneWidget);

    await tester.tap(find.text('Clear log'));
    await tester.pumpAndSettle();
    expect(find.text('Clear the log?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(AlertStore.instance.recentEvents.length, 1);

    await tester.tap(find.text('Clear log'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(AlertStore.instance.recentEvents, isEmpty);
    expect(find.text('No sounds yet.'), findsOneWidget);
  });

  testWidgets('the alert page keeps one color when the flash is off', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    AlertStore.instance.screenFlashOn = false;
    SoundCategory category = soundCategories[0];

    await tester.pumpWidget(wrapPage(AlertOverlayScreen(category: category)));
    await tester.pump();

    Color firstColor = alertBackgroundColor(tester);
    await tester.pump(const Duration(milliseconds: 500));
    Color secondColor = alertBackgroundColor(tester);
    expect(firstColor, category.color);
    expect(secondColor, category.color);
  });

  testWidgets('the alert page flashes between two colors', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    SoundCategory category = soundCategories[0];

    await tester.pumpWidget(wrapPage(AlertOverlayScreen(category: category)));
    await tester.pump();

    Color firstColor = alertBackgroundColor(tester);
    await tester.pump(const Duration(milliseconds: 500));
    Color secondColor = alertBackgroundColor(tester);
    expect(firstColor == secondColor, isFalse);
  });

  testWidgets('the alert buzzes the phone as strongly as asked', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    List<String> buzzes = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          buzzes.add('${call.arguments}');
        }
        return null;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      );
    });

    AlertStore.instance.vibrationStrength = 1.0;
    await tester.pumpWidget(
      wrapPage(AlertOverlayScreen(category: soundCategories[0])),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    expect(buzzes.isNotEmpty, isTrue);
    expect(buzzes[0].contains('heavyImpact'), isTrue);
  });

  testWidgets('the settings are still there after leaving the tab', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(const AslComsApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start listening'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Doorbell'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider).first, const Offset(400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Strong'), findsOneWidget);

    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();

    expect(find.text('Listening…'), findsOneWidget);
    expect(find.text('Strong'), findsOneWidget);
    expect(AlertStore.instance.isCategoryEnabled('doorbell'), isFalse);
  });

  testWidgets('the log keeps at most fifty sounds', (
    WidgetTester tester,
  ) async {
    useTallTestScreen(tester);
    for (int index = 0; index < 55; index++) {
      AlertStore.instance.addEvent(
        SoundEvent(
          categoryId: 'siren',
          isTest: true,
          time: DateTime(2026, 5, 4, 9, 5),
        ),
      );
    }

    expect(AlertStore.instance.recentEvents.length, maximumLoggedEvents);
  });

  group('alert setting labels', () {
    test('the vibration slider has three words', () {
      expect(vibrationStrengthLabel(0.0), 'Light');
      expect(vibrationStrengthLabel(0.5), 'Medium');
      expect(vibrationStrengthLabel(1.0), 'Strong');
    });

    test('the flash slider has three words and three speeds', () {
      expect(flashSpeedLabel(0.0), 'Slow');
      expect(flashSpeedLabel(0.5), 'Normal');
      expect(flashSpeedLabel(1.0), 'Fast');
      expect(
        flashInterval(0.0).inMilliseconds > flashInterval(1.0).inMilliseconds,
        isTrue,
      );
    });

    test('a sound event shows the time with two digits', () {
      SoundEvent event = SoundEvent(
        categoryId: 'siren',
        isTest: false,
        time: DateTime(2026, 5, 4, 9, 5),
      );

      expect(event.clockTime(), '09:05');
    });
  });
}

/// Picks one category in the Test alert dropdown.
Future<void> chooseTestCategory(WidgetTester tester, String label) async {
  await tester.tap(find.byType(DropdownButton<String>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Returns the background color of the flashing alert page.
Color alertBackgroundColor(WidgetTester tester) {
  Scaffold alertScaffold = tester.widget<Scaffold>(
    find.descendant(
      of: find.byType(AlertOverlayScreen),
      matching: find.byType(Scaffold),
    ),
  );
  Color? color = alertScaffold.backgroundColor;
  if (color == null) {
    return Colors.transparent;
  }
  return color;
}
