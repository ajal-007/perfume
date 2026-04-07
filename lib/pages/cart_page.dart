import 'package:flutter/material.dart';
import 'package:perfume_application/providers/cart_provider.dart';
import 'package:perfume_application/pages/payment_page.dart';
import 'package:provider/provider.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool isCheckingOut = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<CartProvider>().loadCart());
  }

  Future<void> refreshCart() async {
    await context.read<CartProvider>().loadCart();
  }

  /// 🔥 Confirm delete
  Future<void> confirmDelete(String productId) async {
    final cart = context.read<CartProvider>();

    final confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Remove item"),
        content: const Text("Are you sure you want to remove this item?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      cart.removeItem(productId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("My Cart"),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: refreshCart,
          ),
        ],
      ),

      body: cart.isLoading
          ? const Center(child: CircularProgressIndicator())
          : cart.items.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined,
                          size: 80, color: Colors.white54),
                      SizedBox(height: 10),
                      Text(
                        "Your cart is empty",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: refreshCart,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: cart.items.length,
                          itemBuilder: (context, index) {
                            final item = cart.items[index];
                            final product = item['products'] ?? {};

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E1E1E),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  /// 🖼️ IMAGE
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.network(
                                      product['image_url'] ?? '',
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.image,
                                              color: Colors.white),
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  /// 📦 PRODUCT INFO
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product['name'] ?? 'Unknown',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          "₹${product['price'] ?? 0}",
                                          style: const TextStyle(
                                            color: Colors.amber,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 6),

                                        Text(
                                          "Qty: ${item['quantity']}",
                                          style: const TextStyle(
                                              color: Colors.white70),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// ➕ ➖
                                  Column(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.add,
                                            color: Colors.white),
                                        onPressed: () {
                                          cart.updateQty(
                                            item['product_id'],
                                            item['quantity'] + 1,
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.remove,
                                            color: Colors.white),
                                        onPressed: () {
                                          if (item['quantity'] > 1) {
                                            cart.updateQty(
                                              item['product_id'],
                                              item['quantity'] - 1,
                                            );
                                          } else {
                                            confirmDelete(
                                                item['product_id']);
                                          }
                                        },
                                      ),
                                    ],
                                  ),

                                  /// 🗑️ DELETE
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () =>
                                        confirmDelete(item['product_id']),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    /// 💳 TOTAL + CHECKOUT
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        border: Border(
                          top: BorderSide(color: Colors.white12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Total: ₹${cart.totalPrice.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.amber,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                            ),
                            onPressed: (cart.items.isEmpty || isCheckingOut)
                                ? null
                                : () async {
                                    setState(() => isCheckingOut = true);

                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const PaymentPage(),
                                      ),
                                    );

                                    setState(() => isCheckingOut = false);
                                  },
                            child: isCheckingOut
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.black,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    "Checkout",
                                    style: TextStyle(color: Colors.black),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}