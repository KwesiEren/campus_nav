import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/api_services.dart';

class CategoryProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<Category> _categories = [];
  List<Category> get categories => _categories;

  bool _loading = false;
  bool get loading => _loading;

  Future<void> fetchCategories() async {
    _loading = true;
    notifyListeners();

    try {
      _categories = await _api.fetchCategories();
    } catch (e) {
      print('Error loading categories: $e');
    }

    _loading = false;
    notifyListeners();
  }
}
