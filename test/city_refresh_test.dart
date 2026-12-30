import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:ob_havo/controllers/weather_controller.dart';
import 'package:ob_havo/models/weather_models.dart';
import 'package:ob_havo/services/storage_service.dart';
import 'package:ob_havo/services/weather_service.dart';

class _Storage implements StorageService {
  GeoPlace? saved;

  @override
  Future<void> setUseGps(bool value) async {}

  @override
  Future<void> setPlace(GeoPlace value) async {
    saved = value;
  }

  @override
  Future<void> saveForecast(
    Map<String, dynamic> data,
    GeoPlace place,
    DateTime fetchedAt,
  ) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Weather implements WeatherService {
  final requests = <GeoPlace>[];
  final responses = <Completer<Map<String, dynamic>>>[];

  @override
  Future<Map<String, dynamic>> fetchForecast(GeoPlace place) {
    requests.add(place);
    final result = Completer<Map<String, dynamic>>();
    responses.add(result);
    return result.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _city = GeoPlace(
  name: 'Farg‘ona',
  country: 'Uzbekistan',
  latitude: 40.38,
  longitude: 71.78,
);

const _data = <String, dynamic>{
  'current': {'time': '2026-01-01T12:00', 'temperature_2m': 5, 'weather_code': 1},
  'hourly': {'time': ['2026-01-01T12:00']},
  'daily': {'time': ['2026-01-01']},
};

void main() {
  late _Storage storage;
  late _Weather weather;
  late WeatherController controller;

  setUp(() {
    storage = _Storage();
    weather = _Weather();
    controller = WeatherController(storage, service: weather);
  });
  tearDown(() => controller.dispose());

  test('failed switch preserves displayed city and retry targets new city', () async {
    final first = controller.selectPlace(GeoPlace.tashkent);
    weather.responses.first.complete(_data);
    await first;

    final change = controller.selectPlace(_city);
    weather.responses.last.completeError(const WeatherException('offline'));
    await change;
    expect(controller.offline, isTrue);
    expect(controller.forecast!.place, GeoPlace.tashkent);
    expect(storage.saved, GeoPlace.tashkent);
    expect(controller.requestedPlace, _city);

    final retry = controller.refresh();
    expect(weather.requests.last, _city);
    weather.responses.last.complete(_data);
    await retry;
    expect(controller.offline, isFalse);
    expect(controller.forecast!.place, _city);
    expect(controller.requestedPlace, isNull);
    expect(storage.saved, _city);
  });

  test('a late response cannot overwrite a newer selection', () async {
    final old = controller.selectPlace(GeoPlace.tashkent);
    final latest = controller.selectPlace(_city);
    weather.responses.last.complete(_data);
    await latest;
    weather.responses.first.complete(_data);
    await old;
    expect(controller.forecast!.place, _city);
    expect(storage.saved, _city);
    expect(controller.refreshing, isFalse);
  });
}
