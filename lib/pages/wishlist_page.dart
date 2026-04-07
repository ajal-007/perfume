import 'package:flutter/material.dart';
import '../services/wishlist_service.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistService = WishlistService();

    return Scaffold(
      appBar: AppBar(title: const Text("Wishlist")),

      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: wishlistService.streamWishlist(),
        builder: (context, snapshot) {

      
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

     
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          final items = snapshot.data ?? [];

       
          if (items.isEmpty) {
            return const Center(
              child: Text(
                "No items in wishlist ❤️",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

  
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
          itemBuilder: (context, index) {
  final item = items[index];

  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFF1E1E1E),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [

        // 🖼️ IMAGE
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            item['image_url'], // ✅ FIXED
            height: 70,
            width: 70,
            fit: BoxFit.cover,
          ),
        ),

        const SizedBox(width: 10),

        // 📦 DETAILS
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item['name'], // ✅ FIXED
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 5),
              Text(
                "₹${item['price']}", // ✅ FIXED
                style: const TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // ❌ REMOVE BUTTON (FIXED)
        IconButton(
          onPressed: () {
            wishlistService.toggleWishlist(
              productId: item['product_id'],
            );
          },
          icon: const Icon(Icons.delete, color: Colors.red),
        ),
      ],
    ),
  );
}
          );
        },
      ),
    );
  }
}