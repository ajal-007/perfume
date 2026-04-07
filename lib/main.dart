import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart'; // ✅ ADD THIS
import 'package:perfume_application/pages/cart_page.dart';
import 'package:perfume_application/pages/login_page.dart';
import 'package:perfume_application/pages/mainscreen.dart';
import 'package:perfume_application/pages/wishlist_page.dart';
import 'package:perfume_application/providers/auth_provider.dart';
import 'package:perfume_application/providers/cart_provider.dart';
import 'package:perfume_application/providers/product_provider.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  Stripe.publishableKey = "pk_test_51TGvYFDwdsEssKyivc632VwO0IseAQNt1FcY3hljfVbmIsi60YioMFDGOMRXEsnyN5Vj6z4riCqDA0deKt7YVQfx00q69rHBfD"; // 🔥 replace with your key

  await Supabase.initialize(
    url: 'https://nvgxxwhgkwlrmednhwyz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im52Z3h4d2hna3dscm1lZG5od3l6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM0NjU5ODgsImV4cCI6MjA4OTA0MTk4OH0.ry8lGs74143Ku5CbbrQk9svzb-aGSmOwdrQZiu_OSXk', // ⚠️ keep safe
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
         ChangeNotifierProvider(create: (_) => CartProvider())
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: AuthWrapper(),
        routes: {
    //'/orders': (context) => const OrdersPage(),
    '/wishlist':(context)=>const WishlistPage(),
    '/cart':(context)=>const CartPage(),
  },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;

        if (session != null) {
          return MainScreen();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}