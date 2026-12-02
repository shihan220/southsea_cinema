import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/user_settings.dart';

void main() {
  test('Starts with empty customer details', () {
    final settings = UserSettings();

    expect(settings.name, isEmpty);
    expect(settings.address, isEmpty);
    expect(settings.email, isEmpty);
    expect(settings.patronNumber, isEmpty);
    expect(settings.receiveNewsletter, isFalse);
  });

  test('Stores the customer details provided', () {
    final settings = UserSettings(
      name: 'Alex Smith',
      address: '10 Elm Road, Portsmouth',
      email: 'alex@example.com',
      patronNumber: '001234',
      receiveNewsletter: true,
    );

    expect(settings.name, 'Alex Smith');
    expect(settings.address, '10 Elm Road, Portsmouth');
    expect(settings.email, 'alex@example.com');
    expect(settings.patronNumber, '001234');
    expect(settings.receiveNewsletter, isTrue);
  });
}
