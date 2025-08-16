import 'package:campus_nav/providers/category_provider.dart';
import 'package:campus_nav/providers/event_provider.dart';
import 'package:campus_nav/providers/poi_provider.dart';
import 'package:campus_nav/screens/event_screen.dart';
import 'package:campus_nav/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => POIProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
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
      title: 'Campus Navigation Assistant',
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const MapScreen(),
        '/events': (context) => const EventListScreen(),
        // Add more screens here if needed
      },
    );
  }
}
