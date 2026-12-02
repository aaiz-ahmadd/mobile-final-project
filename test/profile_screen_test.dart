// Widget tests for the Profile page: the validators, the live badge
// preview, saving into ProfileStore, the reset confirm and the values
// still being there when the page is opened again.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/profile_store.dart';
import 'package:final_project/models/user_profile.dart';
import 'package:final_project/screens/profile/profile_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(clearAllStores);

  /// Opens the Profile page on a tall screen.
  Future<void> openProfile(WidgetTester tester) async {
    useTallTestScreen(tester);
    await tester.pumpWidget(wrapPage(const ProfileScreen()));
    await tester.pumpAndSettle();
  }

  /// Returns the form field at this position on the page: 0 name,
  /// 1 badge text, 2 contact name, 3 contact phone.
  Finder formField(int index) {
    return find.byType(TextFormField).at(index);
  }

  testWidgets('an empty name is refused', (WidgetTester tester) async {
    await openProfile(tester);

    await tester.enterText(formField(0), '');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(ProfileStore.instance.currentProfile.name, '');
  });

  testWidgets('a bad phone number is refused', (WidgetTester tester) async {
    await openProfile(tester);

    await tester.enterText(formField(0), 'Aaiz');
    await tester.enterText(formField(2), 'Bilal');
    await tester.enterText(formField(3), '123');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(
      find.text('Enter 10 to 13 digits, with an optional + in front.'),
      findsOneWidget,
    );
  });

  testWidgets('a phone without a name is refused', (WidgetTester tester) async {
    await openProfile(tester);

    await tester.enterText(formField(0), 'Aaiz');
    await tester.enterText(formField(3), '03001234567');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(find.text('Please add the name of this contact.'), findsOneWidget);
  });

  testWidgets('the badge preview follows the badge text field', (
    WidgetTester tester,
  ) async {
    await openProfile(tester);

    expect(find.text(defaultBadgeText), findsNWidgets(2));

    await tester.enterText(formField(1), 'I AM DEAF — please write');
    await tester.pumpAndSettle();
    // The field and the red preview card both show the new text.
    expect(find.text('I AM DEAF — please write'), findsNWidgets(2));
  });

  testWidgets('Save keeps the values and updates the summary card', (
    WidgetTester tester,
  ) async {
    await openProfile(tester);

    expect(find.text('Your name'), findsOneWidget);

    await tester.enterText(formField(0), 'Aaiz Ahmad');
    await tester.enterText(formField(1), 'I AM DEAF — write to me');
    await tester.enterText(formField(2), 'Bilal');
    await tester.enterText(formField(3), '+923001234567');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile saved'), findsOneWidget);
    expect(find.text('Aaiz Ahmad'), findsWidgets);
    UserProfile saved = ProfileStore.instance.currentProfile;
    expect(saved.name, 'Aaiz Ahmad');
    expect(saved.badgeText, 'I AM DEAF — write to me');
    expect(saved.emergencyContactName, 'Bilal');
    expect(saved.emergencyContactPhone, '+923001234567');
    await clearSnackBars(tester);
  });

  testWidgets('the saved values come back when the page opens again', (
    WidgetTester tester,
  ) async {
    await openProfile(tester);
    await tester.enterText(formField(0), 'Aaiz Ahmad');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    await clearSnackBars(tester);

    // Opening the page again is the same as leaving and coming back.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(wrapPage(const ProfileScreen()));
    await tester.pumpAndSettle();

    // Three places show the name now: the summary card, the name field
    // and our team credit in the About card.
    expect(find.text('Aaiz Ahmad'), findsNWidgets(3));
  });

  testWidgets('Reset asks first and then clears the form', (
    WidgetTester tester,
  ) async {
    await openProfile(tester);
    await tester.enterText(formField(0), 'Aaiz Ahmad');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    await clearSnackBars(tester);

    await tester.tap(find.text('Reset to defaults'));
    await tester.pumpAndSettle();
    expect(find.text('Reset profile?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(ProfileStore.instance.currentProfile.name, 'Aaiz Ahmad');

    await tester.tap(find.text('Reset to defaults'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Reset'));
    await tester.pumpAndSettle();
    expect(ProfileStore.instance.currentProfile.name, '');
    expect(find.text('Your name'), findsOneWidget);
    await clearSnackBars(tester);
  });

  testWidgets('the About card shows the three team members', (
    WidgetTester tester,
  ) async {
    await openProfile(tester);

    expect(find.text('ASL Coms'), findsOneWidget);
    expect(find.text('Muhammad Bilal'), findsOneWidget);
    expect(find.text('Aaiz Ahmad'), findsOneWidget);
    expect(find.text('Ahmar Hammad'), findsOneWidget);
  });
}
