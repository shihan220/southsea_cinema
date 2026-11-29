import 'package:southsea_cinema/models/basket_item.dart';

class BasketRepository {
  BasketRepository._internal();

  static final instance = BasketRepository._internal();

  final List<BasketItem> _items = [];

  List<BasketItem> getItems() => List<BasketItem>.unmodifiable(_items);

  void addItem(BasketItem item) {
    if (item.quantity <= 0) {
      throw ArgumentError('Choose at least one ticket.');
    }

    _items.add(item);
  }

  void removeItem(int index) => _items.removeAt(index);

  void clear() => _items.clear();

  int getTotalItems() {
    int count = 0;

    for (final item in _items) {
      count += item.quantity;
    }

    return count;
  }

  double getTotal() {
    double total = 0.0;

    for (final item in _items) {
      total += item.lineTotal;
    }

    return total;
  }
}
