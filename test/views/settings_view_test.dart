import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  testWidgets('Shows the customer profile form', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsView()),
    );

    expect(find.text('My Settings'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.text('Patron Number'), findsOneWidget);
    expect(find.text('Receive newsletter and offers'), findsOneWidget);
    expect(find.text('SAVE SETTINGS'), findsOneWidget);
    expect(find.text('CANCEL'), findsOneWidget);

    final newsletterSwitch = tester.widget<Switch>(
      find.byType(Switch),
    );

    expect(newsletterSwitch.value, isFalse);
  });

  testWidgets('Customer can enter details and save', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsView()),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Full name'),
      'Alex Smith',
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Address'),
      '10 Elm Road, Portsmouth',
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Email address'),
      'alex@example.com',
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Patron Number'),
      '001234',
    );

    await tester.ensureVisible(
      find.text('Receive newsletter and offers'),
    );

    await tester.tap(find.text('Receive newsletter and offers'));
    await tester.pumpAndSettle();

    final newsletterSwitch = tester.widget<Switch>(
      find.byType(Switch),
    );

    expect(newsletterSwitch.value, isTrue);

    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pumpAndSettle();

    expect(
      find.text('Settings saved for Alex Smith'),
      findsOneWidget,
    );

    expect(find.text('10 Elm Road, Portsmouth'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(find.text('001234'), findsOneWidget);
  });

  testWidgets('Cancel discards edits before any settings are saved',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));

    await tester.enterText(find.widgetWithText(TextField, 'Full name'), 'Alex');
    await tester.enterText(
        find.widgetWithText(TextField, 'Patron Number'), '1234');
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('CANCEL'));
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.controller!.text, isEmpty);
    }
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('Cancel restores saved details, patron number and preferences',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));

    final savedDetails = {
      'Full name': 'Alex Smith',
      'Address': '10 Elm Road, Portsmouth',
      'Email address': 'alex@example.com',
      'Patron Number': '001234',
    };
    for (final entry in savedDetails.entries) {
      await tester.enterText(
          find.widgetWithText(TextField, entry.key), entry.value);
    }
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pumpAndSettle();

    for (final label in savedDetails.keys) {
      final field = find.widgetWithText(TextField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, 'Changed');
    }
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('CANCEL'));
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    for (final entry in savedDetails.entries) {
      final field =
          tester.widget<TextField>(find.widgetWithText(TextField, entry.key));
      expect(field.controller!.text, entry.value);
    }
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect(find.text('Settings saved for Alex Smith'), findsNothing);
  });
}
