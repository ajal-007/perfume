import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProductProvider extends ChangeNotifier {
  final supabase = Supabase.instance.client;

  List products = [];
  bool isLoading = false;

  Future<void> fetchProducts() async {
    try {
      isLoading = true;
      notifyListeners();

     final data = await supabase
    .from('products')
    .select();
print("DATA: $data");
      products = data;
    } catch (e) {
      print("ERROR: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}