import 'dart:convert';
import 'package:http/http.dart' as http;

// iOS simulator can reach the Mac's localhost directly.
const apiBase = 'http://127.0.0.1:8000';

class Lot {
  final int id;
  final String? name;
  final double lat, lon, distanceM;

  Lot.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        name = j['name'],
        lat = (j['lat'] as num).toDouble(),
        lon = (j['lon'] as num).toDouble(),
        distanceM = (j['distance_m'] as num).toDouble();
}

Future<List<Lot>> searchLots(double lat, double lon, int radiusM) async {
  final res = await http
      .post(
        Uri.parse('$apiBase/parking/search'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'lat': lat, 'lon': lon, 'radius_m': radiusM}),
      )
      .timeout(const Duration(seconds: 10));
  if (res.statusCode != 200) {
    throw Exception('Server error ${res.statusCode}');
  }
  return (jsonDecode(res.body) as List).map((e) => Lot.fromJson(e)).toList();
}