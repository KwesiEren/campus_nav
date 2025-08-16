import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/poi_provider.dart';
import '../providers/event_provider.dart';
import '../widgets/category_slider.dart';
import '../models/poi.dart';
import '../models/event.dart';

class MapScreen extends StatefulWidget {
  final EventOfInterest? focusEvent; // null means general view

  const MapScreen({this.focusEvent, super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    if (widget.focusEvent != null) {
      Future.delayed(Duration.zero, () {
        _centerMapOnEvent(widget.focusEvent!);
        Provider.of<EventProvider>(
          context,
          listen: false,
        ).selectEvent(widget.focusEvent!);
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Provider.of<POIProvider>(context, listen: false).fetchPOIs();
        Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
        Provider.of<EventProvider>(context, listen: false).fetchEvents();
      });
    }
  }

  void _centerMapOnEvent(EventOfInterest event) {
    // Simulated LatLng, you should store lat/lng for events if needed
    _mapController.move(LatLng(6.6745, -1.5714), 17); // Center at event
  }

  void _showPOIDetails(PlaceOfInterest poi) {
    Provider.of<POIProvider>(context, listen: false).selectPOI(poi);
    showModalBottomSheet(
      context: context,
      builder: (_) => _buildPOIBottomSheet(poi),
    );
  }

  void _showEventDetails(EventOfInterest event) {
    showModalBottomSheet(
      context: context,
      builder: (_) => _buildEventBottomSheet(event),
    );
  }

  Widget _buildPOIBottomSheet(PlaceOfInterest poi) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poi.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(poi.description ?? ''),
          Text("Category: ${poi.categoryName}"),
          if (poi.imageUrls.isNotEmpty)
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: poi.imageUrls.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Image.network(poi.imageUrls[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEventBottomSheet(EventOfInterest event) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            event.title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          Text(event.description ?? ''),
          Text("Location: ${event.location}"),
          Text("Starts: ${event.startDate}"),
          Text("Ends: ${event.endDate}"),
          if (event.imageUrl != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Image.network(event.imageUrl!),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBarWithEventButton(BuildContext context) {
    final poiProvider = Provider.of<POIProvider>(context, listen: false);
    final eventProvider = Provider.of<EventProvider>(context, listen: false);

    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search POIs or Events...',
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onChanged: (val) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                poiProvider.search(val);
                eventProvider.search(val);
              });
            },
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.event, color: Colors.blue),
          tooltip: 'See Campus Events',
          onPressed: () {
            Navigator.pushNamed(context, '/events');
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final poiProvider = Provider.of<POIProvider>(context);
    final eventProvider = Provider.of<EventProvider>(context);
    final isFocusedEvent = widget.focusEvent != null;

    final allMarkers = <Marker>[
      ...poiProvider.pois.map(
        (poi) => Marker(
          width: 120,
          height: 80,
          point: LatLng(poi.latitude, poi.longitude),
          child: GestureDetector(
            onTap: () => _showPOIDetails(poi),
            child: Column(
              children: [
                Text(
                  poi.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Image.asset(_getIconForCategory(poi.categoryName), width: 30),
              ],
            ),
          ),
        ),
      ),
      if (isFocusedEvent)
        Marker(
          width: 120,
          height: 80,
          point: LatLng(6.6745, -1.5714), // dummy; get actual event lat/lng
          child: GestureDetector(
            onTap: () => _showEventDetails(widget.focusEvent!),
            child: Column(
              children: [
                Text(
                  widget.focusEvent!.title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Image.asset('assets/icons/event.png', width: 30),
              ],
            ),
          ),
        ),
    ];

    return Scaffold(
      appBar: isFocusedEvent
          ? AppBar(
              title: const Text("Event Location"),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            )
          : null,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: LatLng(6.6745, -1.5714),
              initialZoom: 16,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                subdomains: const ['a', 'b', 'c'],
              ),
              MarkerLayer(markers: allMarkers),
            ],
          ),
          if (!isFocusedEvent)
            Positioned(
              top: 40,
              left: 10,
              right: 10,
              child: Column(
                children: [
                  _buildSearchBarWithEventButton(context),
                  const SizedBox(height: 10),
                  const CategorySlider(), // We'll build this next
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _getIconForCategory(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'hostel':
        return 'assets/icons/hostel.png';
      case 'market':
        return 'assets/icons/market.png';
      case 'station':
        return 'assets/icons/station.png';
      case 'lecture hall':
      case 'lecturing halls':
        return 'assets/icons/classroom.png';
      case 'department':
      case 'departments':
        return 'assets/icons/department.png';
      default:
        return 'assets/icons/marker.png';
    }
  }
}
