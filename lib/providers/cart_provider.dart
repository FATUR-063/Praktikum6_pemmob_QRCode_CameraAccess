import 'package:flutter/foundation.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  double get totalTransaction =>
      _items.fold(0, (sum, item) => sum + item.subtotal);

  void addProduct(Product product) {
    final index = _items.indexWhere((i) => i.product.code == product.code);
    if (index != -1) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void removeByCode(String code) {
    _items.removeWhere((i) => i.product.code == code);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
