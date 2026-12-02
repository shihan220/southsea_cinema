import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/repositories/user_settings_repository.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test('loadSettings returns defaults when nothing is saved', () async {
    final repository = UserSettingsRepository();
    final settings = await repository.loadSettings();

    expect(settings.name, isEmpty);
    expect(settings.address, isEmpty);
    expect(settings.email, isEmpty);
    expect(settings.patronNumber, isEmpty);
    expect(settings.receiveNewsletter, isFalse);
  });

  test('loadSettings reads saved customer details', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({
      'customer_name': 'Alex Smith',
      'customer_address': '10 Elm Road, Portsmouth',
      'customer_email': 'alex@example.com',
      'customer_patron_number': '001234',
      'customer_receive_newsletter': true,
    });

    final repository = UserSettingsRepository();
    final settings = await repository.loadSettings();

    expect(settings.name, 'Alex Smith');
    expect(settings.address, '10 Elm Road, Portsmouth');
    expect(settings.email, 'alex@example.com');
    expect(settings.patronNumber, '001234');
    expect(settings.receiveNewsletter, isTrue);
  });
}
