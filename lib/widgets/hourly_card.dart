import 'package:flutter/material.dart';

import '../controllers/weather_scope.dart';
import '../models/weather_models.dart';
import '../utils/l10n.dart';
import '../utils/units.dart';
import '../utils/weather_palette.dart';
import 'app_card.dart';
import 'weather_icon.dart';

/// Keyingi 24 soat: yon tomonga surib ko‘riladi, ekranda 5 tasi ko‘rinadi.
class HourlyCard extends StatelessWidget {
  const HourlyCard({super.key, required this.forecast});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final c = WeatherScope.of(context);
    final p = c.palette;

    return AppCard(
      palette: p,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: LayoutBuilder(
        builder: (context, box) {
          final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
          final minimum = 74.0 * (scale < 1 ? 1 : scale);
          final visible = ((box.maxWidth - 12) / minimum).floor().clamp(1, 6);
          final itemWidth = (box.maxWidth - 12) / visible;
          return SizedBox(
            height: 170 + 100 * (scale > 1 ? scale - 1 : 0),
            child: ListView.builder(
              key: ValueKey(forecast.place),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              itemCount: forecast.hours.length,
              itemBuilder: (context, index) => SizedBox(
                width: itemWidth,
                child: _HourItem(
                  hour: forecast.hours[index],
                  isNow: !c.offline && index == 0 &&
                      forecast.hours[index].time ==
                          forecast.current.time.copyWith(
                            minute: 0,
                            second: 0,
                            millisecond: 0,
                            microsecond: 0,
                          ),
                  palette: p,
                  s: c.s,
                  tempUnit: c.tempUnit,
                  windUnit: c.windUnit,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HourItem extends StatelessWidget {
  const _HourItem({
    required this.hour,
    required this.isNow,
    required this.palette,
    required this.s,
    required this.tempUnit,
    required this.windUnit,
  });

  final HourWeather hour;
  final bool isNow;
  final WeatherPalette palette;
  final S s;
  final TempUnit tempUnit;
  final WindUnit windUnit;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final rain = hour.precipProb == null ? '–' : '${hour.precipProb}%';

    final temperature = Units.tempText(hour.temperature, tempUnit);
    final condition = s.condition(hour.kind);
    final wind = s.windText(hour.windSpeed, windUnit);
    final when = s.dateTime(hour.time);
    void details() {
      showModalBottomSheet<void>(
        context: context,
        useSafeArea: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(when, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Text('$temperature · $condition',
                    style: Theme.of(context).textTheme.headlineSmall),
                const Divider(height: 32),
                ListTile(
                  leading: const Icon(Icons.water_drop_outlined),
                  title: Text(s.chanceOfRain),
                  subtitle: Text(rain),
                ),
                ListTile(
                  leading: const Icon(Icons.air),
                  title: Text(s.wind),
                  subtitle: Text(wind),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          isNow ? s.now : s.clock(hour.time),
          style: TextStyle(
            color: p.onCard,
            fontSize: 12,
            fontWeight: isNow ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        WeatherIcon(
          kind: hour.kind,
          isDay: hour.isDay,
          size: 28,
          line: p.accent,
          fill: p.card,
        ),
        const SizedBox(height: 6),
        Text(
          Units.tempText(hour.temperature, tempUnit),
          style: TextStyle(
            color: p.onCard,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Icon(Icons.water_drop_outlined, size: 14, color: p.accent),
        Text(rain, style: TextStyle(color: p.onCard, fontSize: 10)),
        const SizedBox(height: 6),
        Icon(Icons.air, size: 14, color: p.accent),
        Text(
          s.windText(hour.windSpeed, windUnit),
          style: TextStyle(color: p.onCard, fontSize: 10),
        ),
      ],
    );
    return Semantics(
      label: '$when, $condition, $temperature, ${s.chanceOfRain} $rain, ${s.wind} $wind',
      button: true,
      excludeSemantics: true,
      onTap: details,
      child: Material(
        color: isNow ? p.accent.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: details,
          child: FittedBox(fit: BoxFit.scaleDown, child: content),
        ),
      ),
    );
  }
}