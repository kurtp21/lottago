import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Position> currentPosition() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw Exception('Location services are off');
  }
  var perm = await Geolocator.checkPermission();
  if (perm == LocationPermission.denied) {
    perm = await Geolocator.requestPermission();
  }
  if (perm == LocationPermission.denied ||
      perm == LocationPermission.deniedForever) {
    throw Exception('Location permission denied');
  }
  return Geolocator.getCurrentPosition();
}

class SavedSpot {
  final double lat, lon;
  final DateTime savedAt;
  SavedSpot(this.lat, this.lon, this.savedAt);

  Map<String, dynamic> toJson() =>
      {'lat': lat, 'lon': lon, 'at': savedAt.toIso8601String()};
  factory SavedSpot.fromJson(Map<String, dynamic> j) =>
      SavedSpot(j['lat'], j['lon'], DateTime.parse(j['at']));
}

const _key = 'spots';

Future<List<SavedSpot>> loadSpots() async {
  final p = await SharedPreferences.getInstance();
  final raw = p.getStringList(_key) ?? [];
  return raw.map((s) => SavedSpot.fromJson(jsonDecode(s))).toList();
}

Future<void> saveSpot(SavedSpot s) async {
  final p = await SharedPreferences.getInstance();
  final raw = p.getStringList(_key) ?? [];
  raw.insert(0, jsonEncode(s.toJson())); // newest first
  await p.setStringList(_key, raw.take(20).toList()); // keep last 20 only
}