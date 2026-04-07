import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:perfume_application/providers/cart_provider.dart';
import 'package:perfume_application/services/order_service.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  CardFieldInputDetails? card;
  bool isLoading = false;

  Future<void> handlePayment() async {
    if (isLoading) return;

    if (card == null || !card!.complete) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Enter valid card details")));
      return;
    }

    setState(() => isLoading = true);

    final supabase = Supabase.instance.client;
    final cart = context.read<CartProvider>();
    final orderService = OrderService();

    try {
      /// 🔥 1. Create Order FIRST
      final orderId = await orderService.createOrder(
        userId: supabase.auth.currentUser!.id,
        total: cart.totalPrice,
        items: cart.items,
      );

      /// 🔥 2. Get PaymentIntent
      final response = await supabase.functions.invoke(
        'create-payment-intent',
        body: {'userId': supabase.auth.currentUser!.id},
      );

      final clientSecret = response.data['clientSecret'];

      /// 🔥 3. Confirm payment (WEB FLOW)
      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
      );

      /// 🔥 4. Mark Paid
      await orderService.markPaid(orderId);

      /// 🔥 5. Clear Cart
      await cart.clearCart();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Payment Successful ✅")));

      Navigator.pop(context);
    } catch (e) {
      handleError(e);
    }

    setState(() => isLoading = false);
  }

  void handleError(dynamic e) {
    String message = "Payment Failed ❌";

    if (e is StripeException) {
      message = e.error.localizedMessage ?? message;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    debugPrint("PAYMENT ERROR: $e");
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Card Payment")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text("Enter Card Details"),
        
              const SizedBox(height: 12),
        
              /// ✅ FIXED CARD FIELD
            Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SizedBox(
            height: 70, // 🔥 MUST be fixed height
            child: CardFormField(
  onCardChanged: (cardDetails) {
    print(cardDetails?.complete);
    setState(() => card = cardDetails);
  },
),
          ),
        ),
        
              const SizedBox(height: 20),
        
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (cart.items.isEmpty || isLoading)
                      ? null
                      : handlePayment,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text("Pay ₹${cart.totalPrice.toStringAsFixed(2)}"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
