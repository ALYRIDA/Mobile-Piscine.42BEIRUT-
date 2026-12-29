import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'city.dart';
import 'weather.dart';

const noConnection = 'Connection problem. Check your internet and try again.';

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
  List<City> _suggestions = [];

  // The last search result, shared by the 3 tabs
  City? _city;
  Map<String, dynamic>? _weather;
  String _message = '';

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

  // Shows a message instead of the weather
  void _showMessage(String text) {
    setState(() {
      _message = text;
      _city = null;
      _weather = null;
    });
  }

  bool _isOld(int request) => !mounted || request != _request;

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
        if (mounted && typing == _typing) _showMessage(noConnection);
      }
    }

    if (!mounted || typing != _typing) return;
    setState(() => _suggestions = cities);
  }

  Future<void> _loadWeather(City city, int request) async {
    try {
      final weather = await fetchWeather(city);
      if (_isOld(request)) return;

      setState(() {
        _city = city;
        _weather = weather;
      });
    } catch (e) {
      if (!_isOld(request)) _showMessage(noConnection);
    }
  }

  void _selectCity(City city) {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _closeSuggestions();
    _showMessage('Loading...');
    _loadWeather(city, ++_request);
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.isEmpty) return;

    final request = ++_request;
    _closeSuggestions();
    _showMessage('Loading...');

    try {
      final cities = await searchCities(query);
      if (_isOld(request)) return;

      if (cities.isEmpty) {
        _showMessage('City not found.');
      } else {
        _selectCity(cities.first);
      }
    } catch (e) {
      if (!_isOld(request)) _showMessage(noConnection);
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
    _showMessage('Locating...');

    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (_isOld(request)) return;

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMessage('No access to your location. Search for a city instead.');
        return;
      }

      final position = await Geolocator.getCurrentPosition();
      try {
        final city = await cityAt(position.latitude, position.longitude);
        if (_isOld(request)) return;

        await _loadWeather(city, request);
      } catch (e) {
        if (!_isOld(request)) _showMessage(noConnection);
      }
    } catch (e) {
      if (!_isOld(request)) {
        _showMessage('Could not get your location. Search for a city instead.');
      }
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
    final city = _city;
    final weather = _weather;

    if (city == null || weather == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('$title\n$_message', textAlign: TextAlign.center),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          '${city.name}\n${city.area}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, color: Colors.blue),
        ),
        const SizedBox(height: 24),
        if (title == 'Currently') ..._currently(weather['current']),
        if (title == 'Today') ..._today(weather['hourly']),
        if (title == 'Weekly') ..._weekly(weather['daily']),
      ],
    );
  }

  List<Widget> _currently(Map<String, dynamic> now) {
    return [
      Text(
        '${now['temperature_2m']} °C',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 48),
      ),
      Text(describe(now['weather_code']), textAlign: TextAlign.center),
      Text('Wind: ${now['wind_speed_10m']} km/h', textAlign: TextAlign.center),
    ];
  }

  List<Widget> _today(Map<String, dynamic> hours) {
    return [
      for (var i = 0; i < 24; i++)
        ListTile(
          leading: Text(hours['time'][i].substring(11)),
          title: Text(
              '${hours['temperature_2m'][i]} °C, ${describe(hours['weather_code'][i])}'),
          subtitle: Text('Wind: ${hours['wind_speed_10m'][i]} km/h'),
        ),
    ];
  }

  List<Widget> _weekly(Map<String, dynamic> days) {
    return [
      for (var i = 0; i < days['time'].length; i++)
        ListTile(
          leading: Text(days['time'][i]),
          title: Text(describe(days['weather_code'][i])),
          subtitle: Text(
              'Min ${days['temperature_2m_min'][i]} °C, max ${days['temperature_2m_max'][i]} °C'),
        ),
    ];
  }
}