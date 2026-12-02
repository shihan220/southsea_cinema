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
    screeningTime: 'Friday 23 Oct 2026, 19:00',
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
    expect(find.text('£0.00'), findsNWidgets(2));
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.text('BUY TICKETS'), findsNothing);
    expect(find.text('UPDATE ORDER'), findsNothing);
  });

  testWidgets('Shows tickets and the total', (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    expect(find.text('film-a'), findsOneWidget);
    expect(find.text('film-b'), findsOneWidget);
    expect(find.byType(Table), findsOneWidget);
    expect(find.text('Item'), findsOneWidget);
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Price'), findsOneWidget);
    expect(find.text('2 Adult'), findsOneWidget);
    expect(find.text('1 Adult'), findsOneWidget);
    expect(find.text('Friday 23 Oct 2026, 19:00'), findsNWidgets(2));
    expect(find.text('Southsea Cinema Room'), findsNWidgets(2));
    expect(find.text('£15.00'), findsOneWidget);
    expect(find.text('£10.00'), findsOneWidget);
    expect(find.text('Service Charge'), findsOneWidget);
    expect(find.text('£4.00'), findsOneWidget);
    expect(find.text('Total Due'), findsOneWidget);
    expect(find.text('£29.00'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline), findsNWidgets(2));
    expect(find.text('BUY TICKETS'), findsOneWidget);
    expect(find.text('UPDATE ORDER'), findsOneWidget);
  });

  testWidgets('Remove updates the basket and total', (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    await tester.tap(find.byTooltip('Remove film-a'));
    await tester.pumpAndSettle();

    expect(find.text('film-a'), findsNothing);
    expect(find.text('film-b'), findsOneWidget);
    expect(find.text('£14.00'), findsOneWidget);
    expect(basket.getItems().length, 1);
    expect(basket.getItems().first.movie.id, 'film-b');

    await tester.tap(find.byTooltip('Remove film-b'));
    await tester.pumpAndSettle();

    expect(basket.getItems(), isEmpty);
    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('£0.00'), findsNWidgets(2));
    expect(find.text('BUY TICKETS'), findsNothing);
  });

  testWidgets('Buy tickets clears the local basket', (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    await tester.ensureVisible(find.text('BUY TICKETS'));
    await tester.tap(find.text('BUY TICKETS'));
    await tester.pumpAndSettle();

    expect(basket.getItems(), isEmpty);
    expect(find.text('film-a'), findsNothing);
    expect(find.text('film-b'), findsNothing);
    expect(find.text('Your basket is empty.'), findsOneWidget);
    expect(find.text('£0.00'), findsNWidgets(2));
    expect(find.text('BUY TICKETS'), findsNothing);
  });

  testWidgets('Quantity changes apply only when the order is updated',
      (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    await tester.tap(find.byTooltip('Change ticket quantity'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 Tickets'));
    await tester.pumpAndSettle();

    expect(basket.getItems().single.quantity, 2);
    expect(find.text('£19.00'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'BUY TICKETS'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('UPDATE ORDER'));
    await tester.pumpAndSettle();

    expect(basket.getItems().single.quantity, 3);
    expect(find.text('3 Adult'), findsOneWidget);
    expect(find.text('£22.50'), findsOneWidget);
    expect(find.text('£26.50'), findsOneWidget);
    expect(find.text('Order updated.'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'BUY TICKETS'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('Removing an item preserves quantity changes on other items',
      (tester) async {
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));
    await tester.pumpWidget(const MaterialApp(home: BasketView()));

    await tester.tap(find.byTooltip('Change ticket quantity').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 Tickets'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove film-a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UPDATE ORDER'));
    await tester.pumpAndSettle();

    expect(basket.getItems().single.movie.id, 'film-b');
    expect(basket.getItems().single.quantity, 3);
    expect(find.text('£34.00'), findsOneWidget);
  });

  testWidgets('Basket table and actions work on a narrow phone',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    basket.addItem(BasketItem(movie: filmA, quantity: 2));
    basket.addItem(BasketItem(movie: filmB, quantity: 1));

    await tester.pumpWidget(const MaterialApp(home: BasketView()));
    await tester.ensureVisible(find.text('UPDATE ORDER'));
    await tester.tap(find.text('UPDATE ORDER'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('BUY TICKETS'));
    await tester.tap(find.text('BUY TICKETS'));
    await tester.pumpAndSettle();

    expect(basket.getItems(), isEmpty);
    expect(tester.takeException(), isNull);
  });
}
