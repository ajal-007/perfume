import 'package:flutter/material.dart';
import 'package:perfume_application/widgets/actionItem.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ActionItem(
          icon: Icons.shopping_bag,
          label: "Orders",
          onTap: () {
            Navigator.pushNamed(context, '/orders');
          },
        ),
        ActionItem(
          icon: Icons.favorite,
          label: "Wishlist",
          onTap: () {
            Navigator.pushNamed(context, '/wishlist');
          },
        ),
        ActionItem(
          icon: Icons.shopping_cart,
          label: "Cart",
          onTap: () {
            Navigator.pushNamed(context, '/cart');
          },
        ),
      ],
    );
  }
  
}