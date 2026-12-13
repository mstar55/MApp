import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'pages/home.dart';

Future<void> requestPermission() async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    await Geolocator.openLocationSettings();
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }

  if (permission == LocationPermission.deniedForever) {
    await Geolocator.openAppSettings();
    throw Exception('Location permissions are permanently denied.');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await requestPermission();
  runApp(const MApp());
}

class MApp extends StatelessWidget {
  const MApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interactive MApp',
      theme: ThemeData(colorScheme: const ColorScheme.dark()),
      home: const MyHomePage(title: 'Interactive MApp'),
    );
  }
}
