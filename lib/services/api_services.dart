import 'package:dio/dio.dart';
import '../config/constants.dart';
import '../models/category.dart';
import '../models/poi.dart';
import '../models/event.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  /// ========== CATEGORY ==========

  Future<List<Category>> fetchCategories() async {
    try {
      final response = await _dio.get('/categories');
      return (response.data as List)
          .map((cat) => Category.fromJson(cat))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// ========== POI ==========

  Future<List<PlaceOfInterest>> fetchPOIs() async {
    try {
      final response = await _dio.get('/pois');
      return (response.data as List)
          .map((poi) => PlaceOfInterest.fromJson(poi))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// ========== EVENTS ==========

  Future<List<EventOfInterest>> fetchEvents() async {
    try {
      final response = await _dio.get('/events');
      return (response.data as List)
          .map((event) => EventOfInterest.fromJson(event))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}
