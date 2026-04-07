import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_stripe/flutter_stripe.dart';

class PaymentService {

  /// 🔥 MAIN PAYMENT FLOW
  Future<void> makePayment({
    required double amount,
    required Function onSuccess,
    required Function onFail,
  }) async {
    try {
      final clientSecret = await _createPaymentIntent(amount);

      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: "Perfume Store",
        ),
      );

      await Stripe.instance.presentPaymentSheet();

      onSuccess();
    } catch (e) {
      print("Payment error: $e");
      onFail();
    }
  }

  /// ✅ THIS IS WHAT YOU WERE MISSING
  Future<String> _createPaymentIntent(double amount) async {
    final response = await http.post(
      Uri.parse("https://nvgxxwhgkwlrmednhwyz.supabase.co/functions/v1/create-payment-intent"), // ⚠️ replace this
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "amount": (amount * 100).toInt(), // ₹ → paise
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to create payment intent");
    }

    final data = jsonDecode(response.body);

    return data['clientSecret'];
  }
}