import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/prayer_service.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';

class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});
  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen> {
  double _lat = 30.0444; // القاهرة افتراضيًا
  double _lng = 31.2357;
  double _tz = 2;
  CalcMethod _method = CalcMethod.egyptian;
  bool _loadingLocation = false;
  String? _locationError;

  Future<void> _useMyLocation() async {
    setState(() {
      _loadingLocation = true;
      _locationError = null;
    });
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() {
          _locationError = 'تم رفض إذن الموقع، سيتم استخدام موقع القاهرة الافتراضي.';
          _loadingLocation = false;
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
        _tz = DateTime.now().timeZoneOffset.inHours.toDouble();
        _loadingLocation = false;
      });
    } catch (e) {
      setState(() {
        _locationError = 'تعذّر تحديد الموقع، سيتم استخدام موقع القاهرة الافتراضي.';
        _loadingLocation = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final times = PrayerService.calculate(
      date: DateTime.now(),
      latitude: _lat,
      longitude: _lng,
      timezoneOffsetHours: _tz,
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
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButton<CalcMethod>(
                            value: _method,
                            isExpanded: true,
                            dropdownColor: AppColors.navyMid,
                            underline: const SizedBox(),
                            items: kCalcParams.entries
                                .map((e) => DropdownMenuItem(
                                      value: e.key,
                                      child: Text(e.value.name),
                                    ))
                                .toList(),
                            onChanged: (v) => setState(() => _method = v!),
                          ),
                        ),
                        IconButton(
                          icon: _loadingLocation
                              ? const SizedBox(
                                  width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Icon(Icons.my_location),
                          onPressed: _loadingLocation ? null : _useMyLocation,
                        ),
                      ],
                    ),
                    if (_locationError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_locationError!, style: const TextStyle(color: Colors.orangeAccent, fontSize: 12)),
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
