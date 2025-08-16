class EventOfInterest {
  final String id;
  final String title;
  final String? description;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String? imageUrl;

  EventOfInterest({
    required this.id,
    required this.title,
    this.description,
    required this.location,
    required this.startDate,
    required this.endDate,
    this.imageUrl,
  });

  factory EventOfInterest.fromJson(Map<String, dynamic> json) {
    return EventOfInterest(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      location: json['location'],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      imageUrl: json['imageUrl'], // this is from the API, already complete URL
    );
  }
}
