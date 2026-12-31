# Ob-havo

14-day weather forecasts with city search, GPS and a local cache.

## How a forecast loads

1. [WeatherController](lib/controllers/weather_controller.dart) reads preferences and the last saved forecast before the first network request.
2. With GPS enabled, the app requests coordinates and uses BigDataCloud for reverse geocoding. You can also search for a city manually.
3. [WeatherService](lib/services/weather_service.dart) requests Open-Meteo data without an API key. The app displays up to 24 hourly entries and a 14-day outlook.
4. If a refresh fails, the last available forecast stays visible with its original city and update time. Only one forecast is cached.

## Manual check

Load Tashkent, go offline, then select another saved city. Check that the previous forecast still says Tashkent. Check that the banner names the city that failed to load. Reconnect and tap Retry. Check that both the city and the readings change.

## Run locally

Install Flutter with a Dart SDK matching [pubspec.yaml](pubspec.yaml). Start an emulator or connect a device, then run these commands from the project root.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

## Hourly details

Tap an hour to inspect its date, condition, wind and rain probability. With the network disabled, the banner shows the last update in device time. Cached hours use city clock labels instead of “Now”.
