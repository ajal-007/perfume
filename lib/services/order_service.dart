import 'package:supabase_flutter/supabase_flutter.dart';

class OrderService {
  final supabase = Supabase.instance.client;

  Future<String> createOrder({
    required String userId,
    required double total,
    required List items,
  }) async {
    final order = await supabase
        .from('orders')
        .insert({
          'user_id': userId,
          'total': total,
          'status': 'pending',
        })
        .select()
        .single();

    final orderId = order['id'];

    for (var item in items) {
      await supabase.from('order_items').insert({
        'order_id': orderId,
        'product_id': item['product_id'],
        'quantity': item['quantity'],
      });
    }

    return orderId;
  }

  Future<void> markPaid(String orderId) async {
    await supabase
        .from('orders')
        .update({'status': 'paid'})
        .eq('id', orderId);
  }
}