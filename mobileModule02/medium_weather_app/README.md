# Module 02 - medium_weather_app

A Flutter weather app. It gets the weather for your GPS position or for a city
you search, and shows it in 3 tabs: Currently, Today and Weekly.

## Run

```bash
flutter pub get
flutter run -d chrome
```

## Files

| File | Role |
|---|---|
| `lib/main.dart` | The screen: search bar, location button, 3 tabs, messages |
| `lib/city.dart` | The `City` class and the city search API |
| `lib/weather.dart` | The weather API, the GPS-to-city-name API, weather descriptions |

## Where I call the APIs

| API | What it does | Function | Called from (`lib/main.dart`) |
|---|---|---|---|
| Open-Meteo Geocoding | city name → list of cities with coordinates | `searchCities()` in `lib/city.dart` | `_onTyping()` and `_search()` |
| Open-Meteo Forecast | coordinates → weather | `fetchWeather()` in `lib/weather.dart` | `_loadWeather()` |
| BigDataCloud | GPS coordinates → city name | `cityAt()` in `lib/weather.dart` | `_useMyLocation()` |

The GPS position is **not** an API call. It comes from the device with
`Geolocator.getCurrentPosition()` in `_useMyLocation()`.

None of these APIs needs a key.

## Where I get the data as JSON

The API answers with text in `response.body`. `jsonDecode()` turns this text
into Dart Maps and Lists. This happens in two places.

**1. City search:** `searchCities()` in `lib/city.dart`

```dart
final response = await http.get(url).timeout(const Duration(seconds: 10));
if (response.statusCode != 200) throw Exception('API error');

final List results = jsonDecode(response.body)['results'] ?? [];
return results.map((json) => City.fromJson(json)).toList();
```

If the city does not exist, the API sends no `results`, so `?? []` gives an
empty list and the app shows "City not found."

**2. Weather and GPS city name:** `_getJson()` in `lib/weather.dart`

```dart
final response = await http.get(url).timeout(const Duration(seconds: 10));
if (response.statusCode != 200) throw Exception('API error');
return jsonDecode(response.body);
```

`fetchWeather()` and `cityAt()` both use it.

## Where I use the JSON

`City.fromJson` reads `name`, `admin1` (the region), `country`, `latitude` and
`longitude`.

The weather is saved in `_weather`, and each tab reads its own part:

| Tab | JSON part | Shows |
|---|---|---|
| Currently | `weather['current']` | temperature, description, wind |
| Today | `weather['hourly']` | time, temperature, description, wind |
| Weekly | `weather['daily']` | date, min and max temperature, description |

The API sends the weather as a number (`weather_code`). `describe()` in
`lib/weather.dart` turns it into text, for example `0` → "Clear".

## The full path of a search

1. The user types "Paris". `searchCities()` calls the geocoding API.
2. The JSON becomes a list of `City` objects, shown as suggestions.
3. The user picks one. `fetchWeather()` sends its coordinates to the forecast API.
4. The JSON is saved in `_weather` with `setState()`.
5. The screen rebuilds and the 3 tabs show the new weather.

## Errors

| Problem | Message |
|---|---|
| Location permission denied | No access to your location. Search for a city instead. |
| GPS not available | Could not get your location. Search for a city instead. |
| City does not exist | City not found. |
| No internet, API error, or no answer after 10 seconds | Connection problem. Check your internet and try again. |

## See the raw JSON

Open these in a browser:

- City search: <https://geocoding-api.open-meteo.com/v1/search?name=Paris&count=5>
- Weather: <https://api.open-meteo.com/v1/forecast?latitude=48.85&longitude=2.35&current=temperature_2m,weather_code,wind_speed_10m&hourly=temperature_2m,weather_code,wind_speed_10m&daily=weather_code,temperature_2m_min,temperature_2m_max&timezone=auto>
- GPS to city name: <https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=48.85&longitude=2.35&localityLanguage=en>
