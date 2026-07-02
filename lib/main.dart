import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'app/app.dart';
import 'features/auth/providers/mock_data.dart';
import 'firebase_options.dart';
import 'services/firestore/seed_data.dart';


Future<bool> _requestLocationPermission() async {
  try {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Location permission denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Location permissions are permanently denied');
      return false;
    }

    return true;
  } catch (e) {
    debugPrint('Location permission error: $e');
    return false;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load();

  await _requestLocationPermission();

  await MockData.loadFromPrefs();

  try {
    if (kIsWeb) {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    } else {
      await Firebase.initializeApp();
    }
    await FirestoreSeeder.seedIfEmpty();
  } catch (e) {
    debugPrint('Firebase initialization skipped: $e');
    debugPrint('App will use mock data as fallback');
  }

  runApp(
    const ProviderScope(
      child: HomeServeApp(),
    ),
  );
}
