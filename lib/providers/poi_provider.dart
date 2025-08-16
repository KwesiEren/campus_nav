import 'package:flutter/foundation.dart';
import '../models/poi.dart';
import '../services/api_services.dart';

class POIProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<PlaceOfInterest> _allPOIs = [];
  List<PlaceOfInterest> _visiblePOIs = [];
  String? _selectedCategory;
  int? _selectedCategoryId;
  String _searchQuery = '';
  PlaceOfInterest? _selectedPOI;

  List<PlaceOfInterest> get pois => _visiblePOIs;
  PlaceOfInterest? get selectedPOI => _selectedPOI;
  bool get isFiltered => _selectedCategory != null || _searchQuery.isNotEmpty;

  bool _loading = false;
  bool get loading => _loading;

  Future<void> fetchPOIs() async {
    _loading = true;
    notifyListeners();

    try {
      _allPOIs = await _api.fetchPOIs();
      _applyFilters();
    } catch (e) {
      if (kDebugMode) print('Error fetching POIs: $e');
    }

    _loading = false;
    notifyListeners();
  }

  void _applyFilters() {
    _visiblePOIs = _allPOIs.where((poi) {
      final matchesCategory =
          _selectedCategoryId == null || poi.categoryId == _selectedCategoryId;
      final matchesSearch =
          _searchQuery.isEmpty ||
          poi.name.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
    notifyListeners();
  }

  void selectCategory(String? categoryName) {
    _selectedCategory = categoryName == 'All' ? null : categoryName;
    _applyFilters();
  }

  void selectCategoryById(int? id) {
    _selectedCategoryId = id;
    _applyFilters();
  }

  void search(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void clearFilters() {
    _selectedCategory = null;
    _searchQuery = '';
    _applyFilters();
  }

  void selectPOI(PlaceOfInterest poi) {
    _selectedPOI = poi;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPOI = null;
    notifyListeners();
  }
}
