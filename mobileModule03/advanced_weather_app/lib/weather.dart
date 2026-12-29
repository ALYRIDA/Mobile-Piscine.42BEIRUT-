import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'city.dart';

Future<Map<String, dynamic>> _getJson(Uri url) async {
  final response = await http.get(url).timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) throw Exception('API error');
  return jsonDecode(response.body);
}

Future<Map<String, dynamic>> fetchWeather(City city) {
  const values = 'temperature_2m,weather_code,wind_speed_10m';

  return _getJson(Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '${city.latitude}',
    'longitude': '${city.longitude}',
    'current': values,
    'hourly': values,
    'daily': 'weather_code,temperature_2m_min,temperature_2m_max',
    'timezone': 'auto',
  }));
}

Future<City> cityAt(double latitude, double longitude) async {
  final json = await _getJson(
      Uri.https('api.bigdatacloud.net', '/data/reverse-geocode-client', {
    'latitude': '$latitude',
    'longitude': '$longitude',
    'localityLanguage': 'en',
  }));

  return City.fromJson({
    'name': json['city'] != '' ? json['city'] : json['locality'],
    'admin1': json['principalSubdivision'],
    'country': json['countryName'],
    'latitude': latitude,
    'longitude': longitude,
  });
}

String describe(int code) {
  if (code == 0) return 'Clear';
  if (code <= 3) return 'Cloudy';
  if (code <= 48) return 'Foggy';
  if (code <= 57) return 'Drizzle';
  if (code <= 67) return 'Rainy';
  if (code <= 77) return 'Snowy';
  if (code <= 82) return 'Rain showers';
  if (code <= 86) return 'Snow showers';
  return 'Thunderstorm';
}

IconData iconFor(int code) {
  if (code == 0) return Icons.wb_sunny;
  if (code <= 3) return Icons.cloud;
  if (code <= 48) return Icons.foggy;
  if (code <= 67) return Icons.water_drop;
  if (code <= 77) return Icons.ac_unit;
  if (code <= 82) return Icons.water_drop;
  if (code <= 86) return Icons.ac_unit;
  return Icons.thunderstorm;
}
