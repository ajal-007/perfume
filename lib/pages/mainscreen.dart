import 'package:flutter/material.dart';
import 'package:perfume_application/services/cart_services.dart';

import '../services/wishlist_service.dart';

import 'home_page.dart';
import 'wishlist_page.dart';
import 'cart_page.dart';
import 'profile_page.dart';

class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;

  final List<Widget> pages = [
    HomePage(),
    WishlistPage(),
    CartPage(),
    ProfilePage(),
  ];

  final cartService = CartService();
  final wishlistService = WishlistService();

  late final Stream<List<Map<String, dynamic>>> cartStream;
  late final Stream<List<Map<String, dynamic>>> wishlistStream;

  @override
  void initState() {
    super.initState();

    // ✅ Initialize once (important optimization)
    cartStream = cartService.streamCart();
    wishlistStream = wishlistService.streamWishlist();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() => currentIndex = index);
        },
        type: BottomNavigationBarType.fixed,

        items: [

          // 🔥 HOME
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),

          // 🔥 WISHLIST
          BottomNavigationBarItem(
            icon: _buildWishlistBadge(),
            label: "Wishlist",
          ),

          // 🔥 CART
          BottomNavigationBarItem(
            icon: _buildCartBadge(),
            label: "Cart",
          ),

          // 🔥 PROFILE
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  // ================================
  // 🔥 WISHLIST BADGE
  // ================================
  Widget _buildWishlistBadge() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: wishlistStream,
      builder: (context, snapshot) {

        if (snapshot.hasError) {
          return const Icon(Icons.favorite_border);
        }

        if (!snapshot.hasData) {
          return const Icon(Icons.favorite_border);
        }

        final count = snapshot.data!.length;

        return _badgeIcon(
          icon: Icons.favorite_border,
          count: count,
        );
      },
    );
  }

  // ================================
  // 🔥 CART BADGE
  // ================================
  Widget _buildCartBadge() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: cartStream,
      builder: (context, snapshot) {

        if (snapshot.hasError) {
          return const Icon(Icons.shopping_cart);
        }

        if (!snapshot.hasData) {
          return const Icon(Icons.shopping_cart);
        }

        int totalItems = 0;
        for (var item in snapshot.data!) {
          totalItems += item['quantity'] as int;
        }

        return _badgeIcon(
          icon: Icons.shopping_cart,
          count: totalItems,
        );
      },
    );
  }

  // ================================
  // 🔥 REUSABLE BADGE WIDGET
  // ================================
  Widget _badgeIcon({
    required IconData icon,
    required int count,
  }) {
    return Stack(
      children: [
        Icon(icon),

        if (count > 0)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
}