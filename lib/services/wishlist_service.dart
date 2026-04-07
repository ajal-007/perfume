import 'package:supabase_flutter/supabase_flutter.dart';

class WishlistService {
  final supabase = Supabase.instance.client;

  String get userId => supabase.auth.currentUser!.id;

  // ✅ STREAM with JOIN
 Stream<List<Map<String, dynamic>>> streamWishlist() {
  return supabase
      .from('wishlist_with_products')
      .stream(primaryKey: ['id'])
      .eq('user_id', userId);
}

  Future<List> fetchWishlist() async {
    final response = await supabase
        .from('wishlist_items')
        .select('''
          id,
          product_id,
          products (
            id,
            name,
            image_url,
            price
          )
        ''')
        .eq('user_id', userId);

    return response;
  }

  // ✅ TOGGLE (ONLY store product_id)
  Future<void> toggleWishlist({
    required String productId,
  }) async {
    final existing = await supabase
        .from('wishlist_items')
        .select()
        .eq('user_id', userId)
        .eq('product_id', productId);

    if (existing.isNotEmpty) {
      await supabase
          .from('wishlist_items')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
    } else {
      await supabase.from('wishlist_items').insert({
        'user_id': userId,
        'product_id': productId,
      });
    }
  }
}