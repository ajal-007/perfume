import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartProvider extends ChangeNotifier {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> items = [];
  bool isLoading = false;

  String get userId => supabase.auth.currentUser!.id;

 double get totalPrice => items.fold(
  0.0,
  (sum, item) {
    final price = (item['products']?['price'] ?? 0).toDouble();
    final qty = (item['quantity'] ?? 0);
    return sum + (price * qty);
  },
);

  // 🔄 LOAD CART
  Future<void> loadCart() async {
    isLoading = true;
    notifyListeners();

    try {
      final data = await supabase
    .from('cart_items')
    .select('*, products(*)') // 👈 JOIN
    .eq('user_id', userId);

      items = List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("Load error: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // ➕ ADD (Optimistic)
 Future<void> addItem(Map<String, dynamic> product) async {
  final index =
      items.indexWhere((i) => i['product_id'] == product['id']);

  if (index != -1) {
    items[index]['quantity'] += 1;
  } else {
    items.add({
      'product_id': product['id'],
      'products': product, // 👈 store product data locally
      'quantity': 1,
    });
  }

  notifyListeners();

  try {
    await supabase.from('cart_items').upsert({
      'user_id': userId,
      'product_id': product['id'],
      'quantity': items[index != -1 ? index : items.length - 1]['quantity'],
    });
  } catch (e) {
    debugPrint("Add error: $e");
  }
}

  // 🔄 UPDATE QTY
  Future<void> updateQty(String productId, int qty) async {
    final item = items.firstWhere((i) => i['product_id'] == productId);
    item['quantity'] = qty;

    notifyListeners();

    await supabase
        .from('cart_items')
        .update({'quantity': qty})
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  // ❌ REMOVE
  Future<void> removeItem(String productId) async {
    items.removeWhere((i) => i['product_id'] == productId);
    notifyListeners();

    await supabase
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  // 🧹 CLEAR
  Future<void> clearCart() async {
    items.clear();
    notifyListeners();

    await supabase
        .from('cart_items')
        .delete()
        .eq('user_id', userId);
  }
}