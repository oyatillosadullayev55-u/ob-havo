import 'package:flutter_test/flutter_test.dart';
import 'package:ob_havo/models/weather_models.dart';

void main() {
  Forecast parse(String hour, {num? temperature = 0}) => Forecast.fromApi({
    'current': {
      'time': '2026-01-01T12:15',
      'temperature_2m': temperature,
      'weather_code': 0,
    },
    'hourly': {
      'time': [hour],
      'temperature_2m': [7],
    },
    'daily': {
      'time': ['2026-01-01'],
    },
  }, GeoPlace.tashkent);

  test('zero is valid, missing temperature is not', () {
    expect(parse('2026-01-01T12:00').current.temperature, 0);
    expect(() => parse('2026-01-01T12:00', temperature: null),
        throwsFormatException);
  });

  test('past hours are never recycled as future readings', () {
    expect(() => parse('2026-01-01T11:00'), throwsFormatException);
    expect(parse('2026-01-01T13:00').hours.first.temperature, 7);
  });
}
