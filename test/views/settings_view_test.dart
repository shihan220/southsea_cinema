import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  testWidgets('Shows the customer profile form', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SettingsView()),
    );

    expect(find.text('My Settings'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(3));
    expect(find.text('Receive newsletter and offers'), findsOneWidget);
    expect(find.text('Save Settings'), findsOneWidget);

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

    await tester.ensureVisible(
      find.text('Receive newsletter and offers'),
    );

    await tester.tap(find.text('Receive newsletter and offers'));
    await tester.pumpAndSettle();

    final newsletterSwitch = tester.widget<Switch>(
      find.byType(Switch),
    );

    expect(newsletterSwitch.value, isTrue);

    await tester.ensureVisible(find.text('Save Settings'));
    await tester.tap(find.text('Save Settings'));
    await tester.pumpAndSettle();

    expect(
      find.text('Settings saved for Alex Smith'),
      findsOneWidget,
    );

    expect(find.text('10 Elm Road, Portsmouth'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
  });
}