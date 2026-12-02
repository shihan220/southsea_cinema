import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

Movie makeMovie(String id, double price) {
  return Movie(
    id: id,
    title: id,
    synopsis: 'A test film.',
    ageRating: '12A',
    runtime: '120 minutes',
    screeningTime: 'Friday, 19:00',
    ticketPrice: price,
    imagePath: '',
  );
}

void main() {
  final basket = BasketRepository.instance;

  final filmA = makeMovie('film-a', 7.50);
  final filmB = makeMovie('film-b', 10.00);

  // Start every test with an empty basket.
  setUp(() {
    basket.clear();
  });

  test('Basket starts empty', () {
    expect(basket.getItems(), isEmpty);
    expect(basket.getTotalItems(), 0);
    expect(basket.getTotal(), 0.0);
  });

  test('Adds tickets and calculates the total', () {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    expect(basket.getItems().length, 2);
    expect(basket.getItems()[0].movie.id, 'film-a');
    expect(basket.getItems()[0].quantity, 2);
    expect(basket.getItems()[1].movie.id, 'film-b');

    expect(basket.getTotalItems(), 3);
    expect(basket.getTotal(), 25.0);
  });

  test('Removes the selected basket entry', () {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    basket.removeItem(0);

    expect(basket.getItems().length, 1);
    expect(basket.getItems().first.movie.id, 'film-b');
    expect(basket.getTotalItems(), 1);
    expect(basket.getTotal(), 10.0);
  });

  test('Clears the basket', () {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));

    basket.clear();

    expect(basket.getItems(), isEmpty);
    expect(basket.getTotalItems(), 0);
    expect(basket.getTotal(), 0.0);
  });

  test('Rejects zero and negative quantities', () {
    for (final quantity in [0, -1]) {
      expect(
        () => basket.addItem(
          BasketItem(movie: filmA, quantity: quantity),
        ),
        throwsArgumentError,
      );
    }

    expect(basket.getItems(), isEmpty);
  });

  test('Charges once per order and waives the charge for an empty basket', () {
    expect(basket.getServiceCharge(), 0.0);
    expect(basket.getTotalDue(), 0.0);

    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));
    expect(basket.getServiceCharge(), 4.0);
    expect(basket.getTotalDue(), 29.0);

    basket.updateQuantity(0, 3);
    expect(basket.getTotalItems(), 4);
    expect(basket.getTotalDue(), 36.5);

    basket.removeItem(0);
    expect(basket.getTotalDue(), 14.0);
    basket.removeItem(0);
    expect(basket.getServiceCharge(), 0.0);
    expect(basket.getTotalDue(), 0.0);
  });

  test('Rejects invalid quantity updates without changing the order', () {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    for (final quantity in [0, -1]) {
      expect(() => basket.updateQuantity(0, quantity), throwsArgumentError);
    }
    expect(basket.getItems().single.quantity, 2);
    expect(basket.getTotalDue(), 19.0);
  });
}
