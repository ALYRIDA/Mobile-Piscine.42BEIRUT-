import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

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

  // Goes up on every new action, so a slow GPS answer can't replace a newer search
  int _request = 0;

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

  void _search(String value) {
    final city = value.trim();
    if (city.isEmpty) return;

    _request++;
    _show(city);
  }

  void _clearSearch() {
    _request++;
    _searchController.clear();
    _show('');
  }

  Future<void> _useMyLocation() async {
    final request = ++_request;
    _searchController.clear();
    _show('Locating...');

    final result = await _findLocation();

    // Ignore the answer if the screen closed or something newer happened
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
        body: TabBarView(
          children: [
            _buildTab('Currently'),
            _buildTab('Today'),
            _buildTab('Weekly'),
          ],
        ),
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