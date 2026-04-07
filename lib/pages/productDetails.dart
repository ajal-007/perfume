import 'package:flutter/material.dart';
import 'package:perfume_application/pages/payment_page.dart';
import '../services/cart_services.dart';
import '../services/wishlist_service.dart';

class ProductDetailsPage extends StatefulWidget {
  final String id;
  final String name;
  final String image;
  final double price;
  final String description;

  const ProductDetailsPage({
    super.key,
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int quantity = 1;

  final cartService = CartService();
  final wishlistService = WishlistService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Column(
        children: [
          // 🔥 IMAGE SECTION
          Stack(
            children: [
              Image.network(
                widget.image,
                height: 300,
                width: double.infinity,
                fit: BoxFit.cover,
              ),

              Container(
                height: 300,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              // 🔙 BACK
              Positioned(
                top: 40,
                left: 10,
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),

              // ❤️ REALTIME WISHLIST BUTTON
              Positioned(
                top: 40,
                right: 10,
                child: StreamBuilder(
                  stream: wishlistService.streamWishlist(),
                  builder: (context, snapshot) {
                    bool isWishlisted = false;

                    if (snapshot.hasData) {
                      final items = snapshot.data!;
                      isWishlisted = items.any(
                        (e) => e['product_id'] == widget.id,
                      );
                    }

                    return CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color: isWishlisted ? Colors.red : Colors.white,
                        ),
                        onPressed: () {
                          wishlistService.toggleWishlist(productId: widget.id);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // 🔥 CONTENT
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFF1E1E1E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "₹${widget.price}",
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.amber,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 🔥 QUANTITY
                    Row(
                      children: [
                        const Text(
                          "Quantity:",
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(width: 10),

                        IconButton(
                          onPressed: () {
                            if (quantity > 1) {
                              setState(() => quantity--);
                            }
                          },
                          icon: const Icon(Icons.remove, color: Colors.white),
                        ),

                        Text(
                          "$quantity",
                          style: const TextStyle(color: Colors.white),
                        ),

                        IconButton(
                          onPressed: () {
                            setState(() => quantity++);
                          },
                          icon: const Icon(Icons.add, color: Colors.white),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      widget.description,
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 🔥 ACTION BAR
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      await cartService.addToCart(
                        productId: widget.id,
                        name: widget.name,
                        image: widget.image,
                        price: widget.price,
                        quantity: quantity,
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Added to cart")),
                      );
                    },
                    child: const Text("Add to Cart"),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PaymentPage()),
                      );
                    },
                    child: const Text("Buy Now"),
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
