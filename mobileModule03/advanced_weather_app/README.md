# Module 03 - advanced_weather_app

A weather app made with Flutter. It shows the weather for your GPS position or
for a city you search, in 3 tabs: Currently, Today and Weekly.

Module 02 connected the app to the APIs. Module 03 is about the design: the
search bar, the background, the weather icons and the charts.

## Run

```bash
flutter pub get
flutter run -d chrome
```

## Files

| File | Role |
|---|---|
| `lib/main.dart` | The screen: search bar, background, 3 tabs, messages |
| `lib/city.dart` | The `City` class and the city search API |
| `lib/weather.dart` | The weather API, the descriptions and the icons |
| `lib/chart.dart` | The temperature chart, used by Today and Weekly |
| `lib/scroll_row.dart` | The list that scrolls sideways, used by Today and Weekly |
| `assets/background.jpg` | The background image |

## How it works

```
Search or GPS → API → JSON → _weather → setState() → 3 tabs
```

| Tab | Data | Function in `lib/main.dart` |
|---|---|---|
| Currently | `weather['current']` | `_currently()` |
| Today | `weather['hourly']` | `_today()` |
| Weekly | `weather['daily']` | `_weekly()` |

The 3 tabs use the same data from the last search, so changing tabs does not
call the API again.

## Exercises

### ex00: Search bar

The search bar has an icon and a hint, so the user knows to type a city. The
suggestions update while typing. The city name is in bold, with the region and
country below. The blue button uses the device location.

- **Design:** `InputDecoration` for the search bar, `IconButton.filled` for the
  location button, `ListView.separated` for the suggestions
- **5 suggestions at most:** `searchCities()` sends `count=5` to the API
- **Code:** `build()` and `_buildSuggestions()` in `lib/main.dart`

### ex01: Background

One image is placed behind the whole app. When the user changes tabs, only the
content moves and the background stays fixed.

- **Only once:** a single `Container` around the `Scaffold`, which is transparent
- **Full screen:** `BoxFit.cover` fills the screen without stretching the image
- **Readable text:** a dark `ColorFilter` on the image
- **Code:** `build()` in `lib/main.dart`

### ex02: Currently tab

Shows the location, temperature, description, weather icon and wind speed. The
temperature is the biggest, because it is what the user looks for first.

- **Icon:** the API sends a number, `weather_code`. `iconFor()` turns it into an
  icon and `describe()` turns it into text
- **Source of the icons:** the Material Icons included with Flutter
- **Code:** `_currently()` in `lib/main.dart`, `iconFor()` in `lib/weather.dart`

### ex03: Today tab

Shows a chart of the temperature and a scrollable list of the 24 hours, with the
time, weather icon, temperature and wind speed.

- **Chart:** made with the `fl_chart` package. Each hour is a point, where x is
  the hour and y is the temperature
- **24 hours:** the API sends 7 days of hours, and `sublist(0, 24)` keeps today
- **Local time:** `timezone=auto` gives the hours of the city
- **Code:** `_today()` in `lib/main.dart`, `lib/chart.dart`, `lib/scroll_row.dart`

### ex04: Weekly tab

Shows 7 days, starting today: a chart with two curves and a scrollable list with
the day, weather icon, maximum and minimum temperatures.

- **Two curves:** `curve()` is called twice, blue for the minimum and orange for
  the maximum. The legend shows which is which
- **Day names:** `names[DateTime.parse(date).weekday - 1]`. `weekday` goes from 1
  to 7 and a list starts at 0, so we subtract 1
- **Code:** `_weekly()` in `lib/main.dart`

## APIs

| API | What it does | Function |
|---|---|---|
| Open-Meteo Geocoding | city name → list of cities | `searchCities()` in `lib/city.dart` |
| Open-Meteo Forecast | coordinates → weather | `fetchWeather()` in `lib/weather.dart` |
| BigDataCloud | GPS coordinates → city name | `cityAt()` in `lib/weather.dart` |

The GPS position comes from the device, with the `geolocator` package. None of
these APIs needs a key.

## Error messages

| Problem | Message |
|---|---|
| Location permission denied | No access to your location. Search for a city instead. |
| GPS not available | Could not get your location. Search for a city instead. |
| City does not exist | City not found. |
| No internet or API error | Connection problem. Check your internet and try again. |
