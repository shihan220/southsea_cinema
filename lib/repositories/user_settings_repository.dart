import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/models/user_settings.dart';

class UserSettingsRepository {
  final _preferences = SharedPreferencesAsync();

  Future<UserSettings> loadSettings() async {
    final settings = UserSettings();

    settings.name = await _preferences.getString('customer_name') ?? '';
    settings.address = await _preferences.getString('customer_address') ?? '';
    settings.email = await _preferences.getString('customer_email') ?? '';
    settings.patronNumber =
        await _preferences.getString('customer_patron_number') ?? '';
    settings.receiveNewsletter =
        await _preferences.getBool('customer_receive_newsletter') ?? false;

    return settings;
  }

  Future<void> saveSettings(UserSettings settings) async {
    await _preferences.setString('customer_name', settings.name);
    await _preferences.setString('customer_address', settings.address);
    await _preferences.setString('customer_email', settings.email);
    await _preferences.setString(
      'customer_patron_number',
      settings.patronNumber,
    );
    await _preferences.setBool(
      'customer_receive_newsletter',
      settings.receiveNewsletter,
    );
  }
}
