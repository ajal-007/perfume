import 'package:supabase_flutter/supabase_flutter.dart';

class CartRepository {
  final supabase = Supabase.instance.client;

  String get userId => supabase.auth.currentUser!.id;

  Future<List<Map<String, dynamic>>> fetchCart() async {
    final res = await supabase
        .from('cart_items')
        .select()
        .eq('user_id', userId);

    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> upsertItem(Map<String, dynamic> item) async {
    await supabase.from('cart_items').upsert(item);
  }

  Future<void> deleteItem(String productId) async {
    await supabase
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  Future<void> updateQty(String productId, int qty) async {
    await supabase
        .from('cart_items')
        .update({'quantity': qty})
        .eq('user_id', userId)
        .eq('product_id', productId);
  }

  Future<void> clearCart() async {
    await supabase.from('cart_items').delete().eq('user_id', userId);
  }
}