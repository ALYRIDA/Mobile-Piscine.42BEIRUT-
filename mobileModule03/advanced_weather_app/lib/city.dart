import 'dart:convert';
import 'package:http/http.dart' as http;

class City {
  City.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        region = json['admin1'] ?? '',
        country = json['country'] ?? '',
        latitude = (json['latitude'] as num).toDouble(),
        longitude = (json['longitude'] as num).toDouble();

  final String name;
  final String region;
  final String country;
  final double latitude;
  final double longitude;

  String get area => [region, country].where((s) => s.isNotEmpty).join(', ');
}

Future<List<City>> searchCities(String query) async {
  final url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
    'name': query,
    'count': '5',
  });

  final response = await http.get(url).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) throw Exception('API error');

  final List results = jsonDecode(response.body)['results'] ?? [];
  return results.map((json) => City.fromJson(json)).toList();
}
