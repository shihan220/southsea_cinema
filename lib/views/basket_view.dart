import 'package:flutter/material.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() {
    return _BasketViewState();
  }
}

class _BasketViewState extends State<BasketView> {
  @override
  Widget build(BuildContext context) {
    final basket = BasketRepository.instance;
    final items = basket.getItems();

    List<Widget> rows = [];

    if (items.isEmpty) {
      rows.add(const Text('Your basket is empty.'));
      rows.add(const SizedBox(height: 20));
    }
    for (int index = 0; index < items.length; index++) {
      final item = items[index];

      rows.add(
        Text(
          item.movie.title,
          style: cinemaHeaderStyle,
        ),
      );

      rows.add(Text('Tickets: ${item.quantity}'));

      rows.add(
        Text('Cost: £${item.lineTotal.toStringAsFixed(2)}'),
      );

      rows.add(
        ElevatedButton(
          onPressed: () {
            setState(() {
              basket.removeItem(index);
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: cinemaBrand,
            foregroundColor: cinemaFontWhite,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: const Text('Remove'),
        ),
      );

      rows.add(const SizedBox(height: 20));
    }

    rows.add(
      Text(
        'Total: £${basket.getTotal().toStringAsFixed(2)}',
        style: cinemaHeaderStyle,
      ),
    );
    if (items.isNotEmpty) {
      rows.add(const SizedBox(height: 20));

      rows.add(
        ElevatedButton(
          onPressed: () {
            setState(() {
              basket.clear();
            });
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: cinemaBrand,
            foregroundColor: cinemaFontWhite,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.zero,
            ),
          ),
          child: const Text('Checkout'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Basket'),
      ),
      drawer: const NavDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: rows,
      ),
    );
  }
}
