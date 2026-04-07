import 'package:flutter/material.dart';
import 'package:perfume_application/pages/productDetails.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/auth_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String selectedCategory = "all";
  final categories = ["all", "men", "women", "unisex"];
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
final filteredProducts = selectedCategory == "all"
    ? productProvider.products
    : productProvider.products
        .where((p) => p['category'] == selectedCategory)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text("Perfumes"),
        actions: [
          IconButton(
            onPressed: () async {
              await auth.logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: productProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : productProvider.products.isEmpty
          ? const Center(child: Text("No products found"))
          :Column(
            children: [

SizedBox(
  height: 50,
  child: ListView.builder(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    scrollDirection: Axis.horizontal,
    itemCount: categories.length,
    itemBuilder: (context, index) {
      final category = categories[index];
      final isSelected = selectedCategory == category;

      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(
            category.toUpperCase(),
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white70,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.5,
            ),
          ),

          selected: isSelected,

          // 🌑 Dark theme colors
          backgroundColor: const Color(0xFF2A2A2A),
          selectedColor: Colors.amber,

          // ✨ Elevation effect
          elevation: isSelected ? 4 : 0,
          shadowColor: Colors.black,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          onSelected: (_) {
            setState(() {
              selectedCategory = category;
            });
          },
        ),
      );
    },
  ),
),


              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredProducts.length,
                
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                
                  itemBuilder: (context, index) {
                    final product = filteredProducts[index];
                
                    return 
                    InkWell(
                       borderRadius: BorderRadius.circular(16),

  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsPage(
          id: product['id'].toString(),
          name: product['name'] ?? '',
          image: product['image_url'] ?? '',
          price: (product['price'] as num).toDouble(),
          description: product['description'] ?? 'No description available',
        ),
      ),
    );
  },

                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                                      
                          // 🌑 DARK CARD
                          color: const Color(0xFF1E1E1E),
                                      
                          // ✨ Soft shadow
                          boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.4),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      )
                          ],
                        ),
                                      
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                                      
                                      // 🖼️ IMAGE
                                      SizedBox(
                                        height: 150,
                                        width: double.infinity,
                                        child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: Stack(
                        children: [
                          Image.network(
                            product['image_url'] ?? '',
                            fit: BoxFit.cover,
                            width: double.infinity,
                                      
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                color: Colors.grey[900],
                                child: const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              );
                            },
                                      
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[900],
                                child: const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.white54,
                                    size: 40,
                                  ),
                                ),
                              );
                            },
                          ),
                                      
                          // 🌫️ Gradient overlay (premium feel)
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.6),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                      ),
                                        ),
                                      ),
                                      
                                      // 📦 CONTENT
                                      Expanded(
                                        child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                                      
                          // 🏷️ BRAND
                          Text(
                            product['brand'] ?? '',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                                      
                          const SizedBox(height: 4),
                                      
                          // 🧴 NAME
                          Text(
                            product['name'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                                      
                          const Spacer(),
                                      
                          // 💰 PRICE + ⭐
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "₹${product['price']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                  fontSize: 14,
                                ),
                              ),
                                      
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 14, color: Colors.amber),
                                  const SizedBox(width: 2),
                                  Text(
                                    "${product['rating'] ?? 0}",
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                                        ),
                                      ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          )
    );
  }
}
