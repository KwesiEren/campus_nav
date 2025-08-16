import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../services/api_services.dart';

class EventProvider with ChangeNotifier {
  final ApiService _api = ApiService();

  List<EventOfInterest> _allEvents = [];
  List<EventOfInterest> _visibleEvents = [];
  String _searchQuery = '';
  EventOfInterest? _selectedEvent;

  List<EventOfInterest> get events => _visibleEvents;
  EventOfInterest? get selectedEvent => _selectedEvent;

  bool _loading = false;
  bool get loading => _loading;

  Future<void> fetchEvents() async {
    _loading = true;
    notifyListeners();

    try {
      _allEvents = await _api.fetchEvents();
      _applySearch();
    } catch (e) {
      if (kDebugMode) print('Error fetching events: $e');
    }

    _loading = false;
    notifyListeners();
  }

  void _applySearch() {
    _visibleEvents = _allEvents.where((event) {
      return _searchQuery.isEmpty ||
          event.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    _applySearch();
  }

  void selectEvent(EventOfInterest event) {
    _selectedEvent = event;
    notifyListeners();
  }

  void clearSelection() {
    _selectedEvent = null;
    notifyListeners();
  }
}
