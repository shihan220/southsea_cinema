import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';
import 'package:southsea_cinema/models/user_settings.dart';
import 'package:southsea_cinema/repositories/user_settings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Shows loading then the customer profile form', (tester) async {
    final store = TestPreferences();
    final loadGate = Completer<void>();
    store.readGate = loadGate;
    SharedPreferencesAsyncPlatform.instance = store;

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    loadGate.complete();
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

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

    final stored = await UserSettingsRepository().loadSettings();
    expect(stored.name, 'Alex Smith');
    expect(stored.address, '10 Elm Road, Portsmouth');
    expect(stored.email, 'alex@example.com');
    expect(stored.patronNumber, '001234');
    expect(stored.receiveNewsletter, isTrue);
  });

  testWidgets('Cancel discards edits before any settings are saved',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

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
    await tester.pumpAndSettle();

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

  testWidgets('Loads saved details and Cancel restores that profile',
      (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
      'customer_name': 'Alex Smith',
      'customer_address': '10 Elm Road, Portsmouth',
      'customer_email': 'alex@example.com',
      'customer_patron_number': '001234',
      'customer_receive_newsletter': true,
    });

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('10 Elm Road, Portsmouth'), findsOneWidget);
    expect(find.text('alex@example.com'), findsOneWidget);
    expect(find.text('001234'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

    await tester.enterText(
        find.widgetWithText(TextField, 'Full name'), 'Changed');
    await tester.enterText(
        find.widgetWithText(TextField, 'Patron Number'), '9999');
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('CANCEL'));
    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Smith'), findsOneWidget);
    expect(find.text('001234'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    expect((await UserSettingsRepository().loadSettings()).name, 'Alex Smith');
  });

  testWidgets('Edited details and newsletter choice survive reopening the form',
      (tester) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
      'customer_name': 'Alex Smith',
      'customer_address': '10 Elm Road, Portsmouth',
      'customer_email': 'alex@example.com',
      'customer_patron_number': '001234',
      'customer_receive_newsletter': true,
    });

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    final editedDetails = {
      'Full name': 'Jamie Taylor',
      'Address': '27 Oak Road, Portsmouth',
      'Email address': 'jamie@example.com',
      'Patron Number': '009876',
    };
    for (final entry in editedDetails.entries) {
      final field = find.widgetWithText(TextField, entry.key);
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.value);
    }
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pumpAndSettle();

    expect(find.text('Settings saved for Jamie Taylor'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    for (final entry in editedDetails.entries) {
      final field = tester.widget<TextField>(
        find.widgetWithText(TextField, entry.key),
      );
      expect(field.controller!.text, entry.value);
    }
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
  });

  testWidgets('A failed load shows an error and can be retried',
      (tester) async {
    final store = TestPreferences();
    store.failReads = true;
    SharedPreferencesAsyncPlatform.instance = store;

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();

    expect(find.text('Could not load your settings. Please try again.'),
        findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('SAVE SETTINGS'), findsNothing);

    store.failReads = false;
    await tester.tap(find.text('TRY AGAIN'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.text('TRY AGAIN'), findsNothing);
  });

  testWidgets('A failed save preserves the saved profile and can be retried',
      (tester) async {
    final store = TestPreferences();
    SharedPreferencesAsyncPlatform.instance = store;
    await UserSettingsRepository()
        .saveSettings(UserSettings(name: 'Alex Smith'));

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.widgetWithText(TextField, 'Full name'), 'Jamie');
    store.failWrites = true;
    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save your settings. Please try again.'),
        findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'SAVE SETTINGS'),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.text('CANCEL'));
    await tester.pumpAndSettle();
    expect(find.text('Alex Smith'), findsOneWidget);
    expect((await UserSettingsRepository().loadSettings()).name, 'Alex Smith');

    store.failWrites = false;
    final nameField = find.widgetWithText(TextField, 'Full name');
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Jamie');
    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pumpAndSettle();

    expect(find.text('Settings saved for Jamie'), findsOneWidget);
    expect((await UserSettingsRepository().loadSettings()).name, 'Jamie');
  });

  testWidgets('Saving disables editing until the values have been stored',
      (tester) async {
    final store = TestPreferences();
    SharedPreferencesAsyncPlatform.instance = store;
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Full name'), 'Alex');

    final saveGate = Completer<void>();
    store.writeGate = saveGate;
    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pump();

    expect(find.text('Saving settings...'), findsOneWidget);
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.readOnly, isTrue);
    }
    expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'CANCEL'))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'SAVE SETTINGS'),
          )
          .onPressed,
      isNull,
    );

    saveGate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Settings saved for Alex'), findsOneWidget);
    expect((await UserSettingsRepository().loadSettings()).name, 'Alex');
  });

  testWidgets('Closing the page while settings load is safe', (tester) async {
    final store = TestPreferences();
    final loadGate = Completer<void>();
    store.readGate = loadGate;
    SharedPreferencesAsyncPlatform.instance = store;

    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpWidget(const SizedBox.shrink());
    loadGate.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Closing the page while saving still stores the profile safely',
      (tester) async {
    final store = TestPreferences();
    SharedPreferencesAsyncPlatform.instance = store;
    await tester.pumpWidget(const MaterialApp(home: SettingsView()));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Full name'), 'Alex');

    final saveGate = Completer<void>();
    store.writeGate = saveGate;
    await tester.ensureVisible(find.text('SAVE SETTINGS'));
    await tester.tap(find.text('SAVE SETTINGS'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    saveGate.complete();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect((await UserSettingsRepository().loadSettings()).name, 'Alex');
  });
}

final class TestPreferences extends InMemorySharedPreferencesAsync {
  TestPreferences() : super.empty();

  bool failReads = false;
  bool failWrites = false;
  Completer<void>? readGate;
  Completer<void>? writeGate;

  @override
  Future<String?> getString(
      String key, SharedPreferencesOptions options) async {
    final gate = readGate;
    if (gate != null) {
      await gate.future;
    }
    if (failReads) {
      throw StateError('Storage could not be read.');
    }
    return super.getString(key, options);
  }

  @override
  Future<bool> setString(
    String key,
    String value,
    SharedPreferencesOptions options,
  ) async {
    final gate = writeGate;
    if (gate != null) {
      await gate.future;
    }
    if (failWrites) {
      throw StateError('Storage could not be written.');
    }
    return super.setString(key, value, options);
  }
}
