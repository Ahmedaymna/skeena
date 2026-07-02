import 'dart:math';

/// طرق الحساب المدعومة (زاوية الفجر/العشاء بالدرجات)
enum CalcMethod { egyptian, mwl, isna, makkah, karachi }

class CalcParams {
  final double fajrAngle;
  final double ishaAngle;
  final String name;
  const CalcParams(this.name, this.fajrAngle, this.ishaAngle);
}

const Map<CalcMethod, CalcParams> kCalcParams = {
  CalcMethod.egyptian: CalcParams('الهيئة المصرية العامة للمساحة', 19.5, 17.5),
  CalcMethod.mwl: CalcParams('رابطة العالم الإسلامي', 18.0, 17.0),
  CalcMethod.isna: CalcParams('الجمعية الإسلامية لأمريكا الشمالية', 15.0, 15.0),
  CalcMethod.makkah: CalcParams('أم القرى - مكة المكرمة', 18.5, 90.0), // isha = 90 دقيقة بعد المغرب (حالة خاصة)
  CalcMethod.karachi: CalcParams('جامعة كراتشي', 18.0, 18.0),
};

class PrayerTimesResult {
  final DateTime fajr, sunrise, dhuhr, asr, maghrib, isha;
  PrayerTimesResult({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  Map<String, DateTime> asMap() => {
        'الفجر': fajr,
        'الشروق': sunrise,
        'الظهر': dhuhr,
        'العصر': asr,
        'المغرب': maghrib,
        'العشاء': isha,
      };
}

/// حساب مواقيت الصلاة بالمعادلات الفلكية القياسية (زاوية الشمس/معادلة الزمن).
class PrayerService {
  static double _deg2rad(double d) => d * pi / 180;
  static double _rad2deg(double r) => r * 180 / pi;

  static PrayerTimesResult calculate({
    required DateTime date,
    required double latitude,
    required double longitude,
    required double timezoneOffsetHours,
    CalcMethod method = CalcMethod.egyptian,
    int asrShadowFactor = 1, // 1 = جمهور الفقهاء (شافعي)، 2 = حنفي
  }) {
    final params = kCalcParams[method]!;
    final dayOfYear = int.parse(
      date.difference(DateTime(date.year, 1, 1)).inDays.toString(),
    ) + 1;

    // معادلة الزمن والانحراف الشمسي (تقريب NOAA المبسّط)
    final gamma = 2 * pi / 365 * (dayOfYear - 1);
    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * cos(gamma) -
            0.032077 * sin(gamma) -
            0.014615 * cos(2 * gamma) -
            0.040849 * sin(2 * gamma));
    final decl = 0.006918 -
        0.399912 * cos(gamma) +
        0.070257 * sin(gamma) -
        0.006758 * cos(2 * gamma) +
        0.000907 * sin(2 * gamma) -
        0.002697 * cos(3 * gamma) +
        0.00148 * sin(3 * gamma);

    double hourAngle(double angleDeg) {
      final lat = _deg2rad(latitude);
      final cosH = (sin(_deg2rad(-angleDeg)) - sin(lat) * sin(decl)) /
          (cos(lat) * cos(decl));
      final clamped = cosH.clamp(-1.0, 1.0);
      return _rad2deg(acos(clamped)) / 15.0; // بالساعات
    }

    final solarNoon = 12 - (longitude / 15) - (eqTime / 60) + timezoneOffsetHours;

    DateTime atHour(double hourDecimal) {
      final h = hourDecimal.floor();
      final m = ((hourDecimal - h) * 60).round();
      return DateTime(date.year, date.month, date.day, 0, 0)
          .add(Duration(hours: h, minutes: m));
    }

    final fajrH = solarNoon - hourAngle(params.fajrAngle);
    final sunriseH = solarNoon - hourAngle(0.833);
    final dhuhrH = solarNoon + 1 / 60; // دقيقة احتياط
    final sunsetH = solarNoon + hourAngle(0.833);
    final maghribH = sunsetH;

    // العصر: زاوية الظل
    final lat = _deg2rad(latitude);
    final asrAngle = _rad2deg(
      atan(1 / (asrShadowFactor + tan((lat - decl).abs()))),
    );
    final asrHourAngle = hourAngle(90 - asrAngle);
    final asrFinal = solarNoon + asrHourAngle;

    double ishaH;
    if (method == CalcMethod.makkah) {
      ishaH = maghribH + (90 / 60); // 90 دقيقة بعد المغرب
    } else {
      ishaH = solarNoon + hourAngle(params.ishaAngle);
    }

    return PrayerTimesResult(
      fajr: atHour(fajrH),
      sunrise: atHour(sunriseH),
      dhuhr: atHour(dhuhrH),
      asr: atHour(asrFinal),
      maghrib: atHour(maghribH),
      isha: atHour(ishaH),
    );
  }

  /// أقرب صلاة قادمة من الآن ضمن قائمة اليوم (أو فجر الغد إن انتهى العشاء)
  static MapEntry<String, DateTime> nextPrayer(PrayerTimesResult times, DateTime now) {
    final map = times.asMap()..remove('الشروق');
    for (final e in map.entries) {
      if (e.value.isAfter(now)) return e;
    }
    // بعد العشاء: أول صلاة غدًا (تقريب: فجر اليوم + 24 ساعة)
    return MapEntry('الفجر', map['الفجر']!.add(const Duration(days: 1)));
  }
}
