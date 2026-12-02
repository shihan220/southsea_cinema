import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/models/user_settings.dart';

class UserSettingsRepository {
  final _preferences = SharedPreferencesAsync();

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