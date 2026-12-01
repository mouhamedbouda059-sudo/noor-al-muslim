import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../app_state.dart';
import '../cities.dart';
import '../theme.dart';

const methods = <String, (String, CalculationMethod)>{
  'mwl': ('رابطة العالم الإسلامي', CalculationMethod.muslim_world_league),
  'egypt': ('الهيئة المصرية للمساحة', CalculationMethod.egyptian),
  'makkah': ('أم القرى', CalculationMethod.umm_al_qura),
  'karachi': ('جامعة العلوم الإسلامية بكراتشي', CalculationMethod.karachi),
  'isna': ('الجمعية الإسلامية لأمريكا الشمالية',
      CalculationMethod.north_america),
};

/// أوقات الصلوات الخمس ليوم محدد، بتوقيت الجهاز.
List<(String, DateTime)> prayerTimes(double latitude, double longitude,
    DateTime date, String method, bool hanafi) {
  final params = (methods[method] ?? methods['mwl']!).$2.getParameters();
  params.madhab = hanafi ? Madhab.hanafi : Madhab.shafi;
  final t = PrayerTimes(
    Coordinates(latitude, longitude),
    DateComponents.from(date),
    params,
  );
  return [
    ('الفجر', t.fajr),
    ('الظهر', t.dhuhr),
    ('العصر', t.asr),
    ('المغرب', t.maghrib),
    ('العشاء', t.isha),
  ];
}

City _cityFor(AppState state) => cities.firstWhere(
      (c) => c.name == state.city,
      orElse: () => cities.first,
    );

List<(String, DateTime)> _timesFor(AppState state, DateTime date) {
  final city = _cityFor(state);
  return prayerTimes(
    state.location?.$1 ?? city.latitude,
    state.location?.$2 ?? city.longitude,
    date,
    state.method,
    state.hanafi,
  );
}

/// الصلاة القادمة (اسمها ووقتها والمكان)، وبعد العشاء فجر الغد.
(String, DateTime, String) nextPrayer(AppState state, DateTime now) {
  final place =
      state.location == null ? _cityFor(state).name : 'موقعي الحالي';
  for (final t in _timesFor(state, now)) {
    if (t.$2.toLocal().isAfter(now)) return (t.$1, t.$2, place);
  }
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final fajr = _timesFor(state, tomorrow).first;
  return (fajr.$1, fajr.$2, place);
}

String formatTime(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal()));

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key, required this.state});

  final AppState state;

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  bool locating = false;

  AppState get state => widget.state;

  Future<void> _locate() async {
    setState(() => locating = true);
    String? problem;
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        problem = 'فعّل خدمة الموقع أو اختر المدينة يدويًا';
      } else {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          problem = 'لم يُسمح بالموقع. اختر المدينة يدويًا';
        } else {
          final p = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 20),
            ),
          );
          state.setLocation(p.latitude, p.longitude);
        }
      }
    } catch (_) {
      problem = 'تعذر تحديد الموقع. اختر المدينة يدويًا';
    }
    if (!mounted) return;
    setState(() => locating = false);
    if (problem != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(problem)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final location = state.location;
            final now = DateTime.now();
            final times = _timesFor(state, now);
            final next = nextPrayer(state, now);
            return ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: darkGreen,
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: Column(
                    children: [
                      DropdownButton<String>(
                        dropdownColor: darkGreen,
                        iconEnabledColor: lightGold,
                        underline: const SizedBox.shrink(),
                        style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 17,
                            color: Colors.white),
                        hint: const Text('موقعي الحالي',
                            style: TextStyle(color: Colors.white)),
                        value:
                            location == null ? _cityFor(state).name : null,
                        items: [
                          for (final c in cities)
                            DropdownMenuItem(
                                value: c.name, child: Text(c.name)),
                        ],
                        onChanged: (v) {
                          if (v != null) state.setCity(v);
                        },
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                            foregroundColor: lightGold),
                        onPressed: locating ? null : _locate,
                        icon: const Icon(Icons.my_location),
                        label: Text(locating
                            ? 'جارٍ تحديد الموقع…'
                            : location == null
                                ? 'استخدم موقعي'
                                : 'تحديث موقعي'),
                      ),
                      const SizedBox(height: 8),
                      const Text('الصلاة القادمة',
                          style: TextStyle(color: mint)),
                      Text(next.$1,
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: lightGold)),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(formatTime(context, next.$2),
                            style: const TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final t in times)
                        Card(
                          color: t.$1 == next.$1
                              ? scheme.secondaryContainer
                              : null,
                          shape: t.$1 == next.$1
                              ? RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  side: const BorderSide(
                                      color: gold, width: 2),
                                )
                              : null,
                          child: ListTile(
                            title: Text(t.$1),
                            trailing: Text(
                              formatTime(context, t.$2),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      const Text('طريقة الحساب'),
                      DropdownButton<String>(
                        isExpanded: true,
                        value: methods.containsKey(state.method)
                            ? state.method
                            : 'mwl',
                        items: [
                          for (final m in methods.entries)
                            DropdownMenuItem(
                                value: m.key, child: Text(m.value.$1)),
                        ],
                        onChanged: (v) {
                          if (v != null) state.setMethod(v);
                        },
                      ),
                      SwitchListTile(
                        title: const Text('حساب العصر على المذهب الحنفي'),
                        value: state.hanafi,
                        onChanged: state.setHanafi,
                      ),
                      Text(
                        'الأوقات محسوبة داخل التطبيق وبتوقيت هاتفك، وقد تختلف '
                        'دقائق عن التقويم المعتمد في بلدك.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
