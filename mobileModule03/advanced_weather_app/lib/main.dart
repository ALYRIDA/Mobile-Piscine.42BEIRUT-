import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'chart.dart';
import 'city.dart';
import 'scroll_row.dart';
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
      // One background behind the whole app, so it stays fixed between tabs
      child: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/background.jpg'),
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: TextField(
              controller: _searchController,
              onChanged: _onTyping,
              onSubmitted: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search for a city...',
                filled: true,
                fillColor: Colors.white12,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSearch,
                ),
              ),
            ),
            actions: [
              IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: Colors.blue),
                icon: const Icon(Icons.near_me, color: Colors.white),
                tooltip: 'Use my location',
                onPressed: _useMyLocation,
              ),
              const SizedBox(width: 8),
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
      ),
    );
  }

  Widget _buildSuggestions() {
    return ListView.separated(
      itemCount: _suggestions.length,
      separatorBuilder: (context, i) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final city = _suggestions[i];
        return ListTile(
          leading: const Icon(Icons.location_city, color: Colors.orange),
          title: Text(
            city.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(city.area),
          onTap: () => _selectCity(city),
        );
      },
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
          city.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        Text(
          city.area,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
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
      const SizedBox(height: 16),
      Text(
        '${now['temperature_2m']} °C',
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 64, color: Colors.orange),
      ),
      const SizedBox(height: 24),
      Text(
        describe(now['weather_code']),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 24),
      ),
      const SizedBox(height: 8),
      Icon(iconFor(now['weather_code']), size: 96, color: Colors.blue),
      const SizedBox(height: 32),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.air, color: Colors.blue),
          const SizedBox(width: 8),
          Text(
            '${now['wind_speed_10m']} km/h',
            style: const TextStyle(fontSize: 20),
          ),
        ],
      ),
    ];
  }

  List<Widget> _today(Map<String, dynamic> hours) {
    // The API sends 7 days of hours, the first 24 are today
    final times = [
      for (var i = 0; i < 24; i++) hours['time'][i].substring(11) as String,
    ];

    return [
      TemperatureChart(
        title: 'Today temperatures',
        labels: times,
        labelStep: 6,
        curves: [curve(hours['temperature_2m'].sublist(0, 24), Colors.orange)],
      ),
      const SizedBox(height: 16),
      ScrollRow(
        children: [
          for (var i = 0; i < 24; i++)
            SizedBox(
              width: 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(times[i]),
                  Icon(iconFor(hours['weather_code'][i]), color: Colors.blue),
                  Text(
                    '${hours['temperature_2m'][i]} °C',
                    style: const TextStyle(fontSize: 18, color: Colors.orange),
                  ),
                  Text('${hours['wind_speed_10m'][i]} km/h'),
                ],
              ),
            ),
        ],
      ),
    ];
  }

  List<Widget> _weekly(Map<String, dynamic> days) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const minColor = Colors.lightBlueAccent;
    const maxColor = Colors.orange;

    // weekday goes from 1 (Monday) to 7 (Sunday)
    final week = [
      for (final date in days['time']) names[DateTime.parse(date).weekday - 1],
    ];

    return [
      TemperatureChart(
        title: 'Weekly temperatures',
        labels: week,
        labelStep: 1,
        curves: [
          curve(days['temperature_2m_min'], minColor),
          curve(days['temperature_2m_max'], maxColor),
        ],
        legend: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.circle, size: 10, color: minColor),
            Text(' Min', style: TextStyle(color: minColor)),
            SizedBox(width: 24),
            Icon(Icons.circle, size: 10, color: maxColor),
            Text(' Max', style: TextStyle(color: maxColor)),
          ],
        ),
      ),
      const SizedBox(height: 16),
      ScrollRow(
        children: [
          for (var i = 0; i < week.length; i++)
            SizedBox(
              width: 120,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Text(
                    week[i],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Icon(iconFor(days['weather_code'][i]), color: Colors.blue),
                  Text(
                    '${days['temperature_2m_max'][i]} °C max',
                    style: const TextStyle(color: maxColor),
                  ),
                  Text(
                    '${days['temperature_2m_min'][i]} °C min',
                    style: const TextStyle(color: minColor),
                  ),
                ],
              ),
            ),
        ],
      ),
    ];
  }
}
