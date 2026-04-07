import 'package:supabase_flutter/supabase_flutter.dart';

class CartService {
  final supabase = Supabase.instance.client;

  String get userId => supabase.auth.currentUser!.id;


  Stream<List<Map<String, dynamic>>> streamCart() {
    return supabase
        .from('cart_items')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId);
  }

  Future<List> fetchCart() async {
    return await supabase
        .from('cart_items')
        .select()
        .eq('user_id', userId);
  }

  
  Future<void> addToCart({
    required String productId,
    required String name,
    required String image,
    required double price,
    int quantity = 1,
  }) async {
    final existing = await supabase
        .from('cart_items')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId);

    if (existing.isNotEmpty) {
      await supabase
          .from('cart_items')
          .update({
            'quantity': existing[0]['quantity'] + quantity
          })
          .eq('user_id', userId)
          .eq('product_id', productId);
    } else {
      await supabase.from('cart_items').insert({
        'user_id': userId,
        'product_id': productId,
        'name': name,
        'image': image,
        'price': price,
        'quantity': quantity,
      });
    }
  }

 
  Future<void> remove(String productId) async {
    await supabase
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  // 🔥 UPDATE QTY
  Future<void> updateQty(String productId, int qty) async {
    await supabase
        .from('cart_items')
        .update({'quantity': qty})
        .eq('user_id', userId)
        .eq('product_id', productId);
  }
}