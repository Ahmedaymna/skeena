import 'package:flutter/material.dart';
import '../services/prayer_service.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';

class CityOption {
  final String name;
  final double lat, lng, tz;
  const CityOption(this.name, this.lat, this.lng, this.tz);
}

const List<CityOption> kCities = [
  CityOption('القاهرة', 30.0444, 31.2357, 2),
  CityOption('الإسكندرية', 31.2001, 29.9187, 2),
  CityOption('مكة المكرمة', 21.3891, 39.8579, 3),
  CityOption('المدينة المنورة', 24.5247, 39.5692, 3),
  CityOption('الرياض', 24.7136, 46.6753, 3),
  CityOption('دبي', 25.2048, 55.2708, 4),
  CityOption('عمّان', 31.9454, 35.9284, 3),
];

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});
  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  CityOption _city = kCities.first;
  CalcMethod _method = CalcMethod.egyptian;

  @override
  Widget build(BuildContext context) {
    final times = PrayerService.calculate(
      date: DateTime.now(),
      latitude: _city.lat,
      longitude: _city.lng,
      timezoneOffsetHours: _city.tz,
      method: _method,
    );
    final map = times.asMap();
    final next = PrayerService.nextPrayer(times, DateTime.now());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GlassCard(
                floating: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButton<CityOption>(
                      value: _city,
                      isExpanded: true,
                      dropdownColor: AppColors.navyMid,
                      underline: const SizedBox(),
                      items: kCities
                          .map((c) => DropdownMenuItem(value: c, child: Text('المدينة: ${c.name}')))
                          .toList(),
                      onChanged: (v) => setState(() => _city = v!),
                    ),
                    const SizedBox(height: 8),
                    DropdownButton<CalcMethod>(
                      value: _method,
                      isExpanded: true,
                      dropdownColor: AppColors.navyMid,
                      underline: const SizedBox(),
                      items: kCalcParams.entries
                          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value.name)))
                          .toList(),
                      onChanged: (v) => setState(() => _method = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ...map.entries.map((e) {
                final isNext = e.key == next.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    floating: false,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key,
                            style: TextStyle(
                                fontSize: 18,
                                color: isNext ? AppColors.gold : null,
                                fontWeight: isNext ? FontWeight.bold : FontWeight.normal)),
                        Text(
                          '${e.value.hour.toString().padLeft(2, '0')}:${e.value.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                              fontSize: 18,
                              color: isNext ? AppColors.gold : null,
                              fontWeight: isNext ? FontWeight.bold : FontWeight.normal),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
