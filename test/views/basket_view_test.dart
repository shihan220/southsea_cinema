import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';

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

  setUp(() {
    basket.clear();
  });

  testWidgets('Shows an empty basket', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('Total: £0.00'), findsOneWidget);
    expect(find.text('Remove'), findsNothing);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('Shows tickets and the total', (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    expect(find.text('film-a'), findsOneWidget);
    expect(find.text('film-b'), findsOneWidget);
    expect(find.text('Tickets: 2'), findsOneWidget);
    expect(find.text('Tickets: 1'), findsOneWidget);
    expect(find.text('Cost: £15.00'), findsOneWidget);
    expect(find.text('Cost: £10.00'), findsOneWidget);
    expect(find.text('Total: £25.00'), findsOneWidget);
    expect(find.text('Remove'), findsNWidgets(2));
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('Remove updates the basket and total', (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    await tester.tap(find.text('Remove').first);
    await tester.pumpAndSettle();

    expect(find.text('film-a'), findsNothing);
    expect(find.text('film-b'), findsOneWidget);
    expect(find.text('Total: £10.00'), findsOneWidget);
    expect(basket.getItems().length, 1);
    expect(basket.getItems().first.movie.id, 'film-b');

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();

    expect(basket.getItems(), isEmpty);
    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('Total: £0.00'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });

  testWidgets('Checkout clears the basket', (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    await tester.ensureVisible(find.text('Checkout'));
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();

    expect(basket.getItems(), isEmpty);
    expect(find.text('film-a'), findsNothing);
    expect(find.text('film-b'), findsNothing);
    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('Total: £0.00'), findsOneWidget);
    expect(find.text('Checkout'), findsNothing);
  });
}
