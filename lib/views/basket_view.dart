import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

class BasketView extends StatefulWidget {
  const BasketView({super.key});

  @override
  State<BasketView> createState() {
    return _BasketViewState();
  }
}

class _BasketViewState extends State<BasketView> {
  final _basket = BasketRepository.instance;
  final Map<int, int> _pendingQuantities = {};
  String? _message;

  void _updateOrder() {
    setState(() {
      for (final entry in _pendingQuantities.entries) {
        _basket.updateQuantity(entry.key, entry.value);
      }
      _pendingQuantities.clear();
      _message = 'Order updated.';
    });
  }

  void _removeItem(int index) {
    setState(() {
      // Remove the basket item first.
      _basket.removeItem(index);

      // Create a new quantity map after removing the item.
      final updatedQuantities = <int, int>{};

      for (final entry in _pendingQuantities.entries) {
        if (entry.key < index) {
          // This item is before the removed item, so its index stays the same.
          updatedQuantities[entry.key] = entry.value;
        } else if (entry.key > index) {
          // This item is after the removed item, so its index moves back by 1.
          updatedQuantities[entry.key - 1] = entry.value;
        }
      }

      _pendingQuantities
        ..clear()
        ..addAll(updatedQuantities);

      _message = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _basket.getItems();

    return Scaffold(
      appBar: AppBar(title: const Text('My Basket')),
      drawer: const NavDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('MY ORDER', style: cinemaHeaderStyle),
            const SizedBox(height: 24),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 24),
                child: Text('Your basket is empty.'),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  // Let narrow screens scroll the table without clipping it.
                  final width =
                      constraints.maxWidth < 340 ? 340.0 : constraints.maxWidth;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: width,
                      child: Table(
                        columnWidths: const {
                          0: FractionColumnWidth(0.22),
                          1: FlexColumnWidth(),
                          2: FixedColumnWidth(64),
                          3: FixedColumnWidth(52),
                        },
                        defaultVerticalAlignment:
                            TableCellVerticalAlignment.top,
                        children: [
                          const TableRow(
                            children: [
                              _OrderCell(
                                  child:
                                      Text('Item', style: cinemaHeaderStyle)),
                              _OrderCell(
                                  child: Text('Details',
                                      style: cinemaHeaderStyle)),
                              _OrderCell(
                                  child: Text('Price',
                                      textAlign: TextAlign.right,
                                      style: cinemaHeaderStyle)),
                              SizedBox.shrink(),
                            ],
                          ),
                          for (int index = 0; index < items.length; index++)
                            TableRow(
                              children: [
                                _OrderCell(
                                  child: PopupMenuButton<int>(
                                    tooltip: 'Change ticket quantity',
                                    initialValue: _pendingQuantities[index] ??
                                        items[index].quantity,
                                    onSelected: (quantity) {
                                      setState(() {
                                        _pendingQuantities[index] = quantity;
                                        _message = null;
                                      });
                                    },
                                    itemBuilder: (context) => [
                                      for (int quantity = 1;
                                          quantity <= 5;
                                          quantity++)
                                        PopupMenuItem(
                                          value: quantity,
                                          child: Text(
                                            '$quantity ${quantity == 1 ? 'Ticket' : 'Tickets'}',
                                          ),
                                        ),
                                    ],
                                    child: Container(
                                      constraints:
                                          const BoxConstraints(minHeight: 40),
                                      alignment: Alignment.topLeft,
                                      child: Text(
                                        '${_pendingQuantities[index] ?? items[index].quantity} '
                                        '${(_pendingQuantities[index] ?? items[index].quantity) == 1 ? 'Ticket' : 'Tickets'}',
                                        style: const TextStyle(
                                          color: cinemaBrand,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                _OrderCell(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('${items[index].quantity} Adult'),
                                      Text(items[index].movie.title),
                                      Text(items[index].movie.screeningTime),
                                      Text(items[index].movie.venue),
                                    ],
                                  ),
                                ),
                                _OrderCell(
                                  child: Text(
                                    '£${items[index].lineTotal.toStringAsFixed(2)}',
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: IconButton.filled(
                                    tooltip:
                                        'Remove ${items[index].movie.title}',
                                    style: IconButton.styleFrom(
                                      backgroundColor: cinemaBrand,
                                      foregroundColor: cinemaFontWhite,
                                      shape: const RoundedRectangleBorder(),
                                    ),
                                    onPressed: () => _removeItem(index),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Service Charge'),
                Text('£${_basket.getServiceCharge().toStringAsFixed(2)}'),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Due', style: cinemaHeaderStyle),
                Text(
                  '£${_basket.getTotalDue().toStringAsFixed(2)}',
                  style: cinemaHeaderStyle,
                ),
              ],
            ),
            if (items.isNotEmpty) ...[
              const SizedBox(height: 28),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 12,
                runSpacing: 12,
                children: [
                  PrimaryButton(label: 'UPDATE ORDER', onPressed: _updateOrder),
                  PrimaryButton(
                    label: 'BUY TICKETS',
                    onPressed: _pendingQuantities.isNotEmpty
                        ? null
                        : () {
                            setState(() {
                              _basket.clear();
                              _message = null;
                            });
                          },
                  ),
                ],
              ),
              if (_pendingQuantities.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child:
                      Text('Select UPDATE ORDER to apply your ticket changes.'),
                ),
            ],
            if (_message != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Semantics(liveRegion: true, child: Text(_message!)),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderCell extends StatelessWidget {
  final Widget child;

  const _OrderCell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 24),
      child: child,
    );
  }
}
