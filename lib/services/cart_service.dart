import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartService extends ChangeNotifier {
  // Map provides fast access to a cart item by product id.
  final Map<int, CartItem> _items = {};
  List<CartItem> get items => _items.values.toList();
  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get total => _items.values.fold(0, (sum, item) => sum + item.total);
  /// Adds one unit of [p]. Returns false when the available stock is already in the bag.
  bool add(Product p) {
    final key = p.id ?? p.name.hashCode;
    final item = _items[key];
    if (item == null) {
      if (p.stock <= 0) return false;
      _items[key] = CartItem(product: p);
    } else {
      if (item.quantity >= p.stock) return false;
      item.quantity++;
    }
    notifyListeners();
    return true;
  }
  void remove(Product p) { _items.remove(p.id ?? p.name.hashCode); notifyListeners(); }
  void change(Product p, int amount) {
    final key = p.id ?? p.name.hashCode;
    final item = _items[key];
    if (item == null) return;
    if (amount > 0 && item.quantity + amount > p.stock) return; // not more than the stock
    item.quantity += amount;
    if (item.quantity <= 0) _items.remove(key);
    notifyListeners();
  }
  void clear() { _items.clear(); notifyListeners(); }
}
