import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'city.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  String _location = '';
  List<City> _suggestions = [];

  // These stop a slow, old answer from replacing a newer one
  int _request = 0;
  int _typing = 0;

  @override
  void initState() {
    super.initState();
    _useMyLocation();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _show(String text) {
    setState(() => _location = text);
  }

  void _closeSuggestions() {
    _typing++;
    setState(() => _suggestions = []);
  }

  Future<void> _onTyping(String value) async {
    final typing = ++_typing;
    final query = value.trim();
    var cities = <City>[];

    if (query.isNotEmpty) {
      try {
        cities = await searchCities(query);
      } catch (e) {
        // Error messages come in ex03
      }
    }

    if (!mounted || typing != _typing) return;
    setState(() => _suggestions = cities);
  }

  void _selectCity(City city) {
    _request++;
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _closeSuggestions();
    _show('${city.name}\n${city.area}');
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;

    final request = ++_request;
    _closeSuggestions();

    try {
      final cities = await searchCities(query);
      if (!mounted || request != _request) return;

      if (cities.isEmpty) {
        _show('City not found.');
      } else {
        _selectCity(cities.first);
      }
    } catch (e) {
      if (!mounted || request != _request) return;
      _show('Could not connect to the server.');
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _closeSuggestions();
  }

  Future<void> _useMyLocation() async {
    final request = ++_request;
    _searchController.clear();
    _closeSuggestions();
    _show('Locating...');

    final result = await _findLocation();

    if (!mounted || request != _request) return;
    _show(result);
  }

  Future<String> _findLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return 'Location is turned off. Search for a city instead.';
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'No access to your location. Search for a city instead.';
      }

      final position = await Geolocator.getCurrentPosition();
      return '${position.latitude}, ${position.longitude}';
    } catch (e) {
      return 'Could not get your location. Search for a city instead.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: TextField(
            controller: _searchController,
            onChanged: _onTyping,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search city...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: _clearSearch,
              ),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.my_location, color: Colors.blue),
              onPressed: _useMyLocation,
            ),
          ],
        ),
        body: _suggestions.isEmpty
            ? TabBarView(
                children: [
                  _buildTab('Currently'),
                  _buildTab('Today'),
                  _buildTab('Weekly'),
                ],
              )
            : _buildSuggestions(),
        bottomNavigationBar: const TabBar(
          labelColor: Colors.blue,
          indicatorColor: Colors.blue,
          tabs: [
            Tab(icon: Icon(Icons.wb_sunny), text: 'Currently'),
            Tab(icon: Icon(Icons.today), text: 'Today'),
            Tab(icon: Icon(Icons.calendar_today), text: 'Weekly'),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestions() {
    return ListView(
      children: [
        for (final city in _suggestions)
          ListTile(
            leading: const Icon(Icons.location_city, color: Colors.blue),
            title: Text(city.name),
            subtitle: Text(city.area),
            onTap: () => _selectCity(city),
          ),
      ],
    );
  }

  Widget _buildTab(String title) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _location,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}