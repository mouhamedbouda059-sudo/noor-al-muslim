import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../app_state.dart';
import '../cities.dart';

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

  String _time(BuildContext context, DateTime time) =>
      MaterialLocalizations.of(context)
          .formatTimeOfDay(TimeOfDay.fromDateTime(time.toLocal()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('مواقيت الصلاة')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final location = state.location;
            final city = cities.firstWhere(
              (c) => c.name == state.city,
              orElse: () => cities.first,
            );
            final now = DateTime.now();
            final times = prayerTimes(
              location?.$1 ?? city.latitude,
              location?.$2 ?? city.longitude,
              now,
              state.method,
              state.hanafi,
            );
            final next =
                times.indexWhere((t) => t.$2.toLocal().isAfter(now));
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButton<String>(
                  isExpanded: true,
                  hint: const Text('موقعي الحالي'),
                  value: location == null ? city.name : null,
                  items: [
                    for (final c in cities)
                      DropdownMenuItem(value: c.name, child: Text(c.name)),
                  ],
                  onChanged: (v) {
                    if (v != null) state.setCity(v);
                  },
                ),
                OutlinedButton.icon(
                  onPressed: locating ? null : _locate,
                  icon: const Icon(Icons.my_location),
                  label: Text(locating
                      ? 'جارٍ تحديد الموقع…'
                      : location == null
                          ? 'استخدم موقعي'
                          : 'تحديث موقعي'),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < times.length; i++)
                  Card(
                    color: i == next
                        ? Theme.of(context).colorScheme.secondaryContainer
                        : null,
                    child: ListTile(
                      title: Text(times[i].$1),
                      subtitle: i == next ? const Text('الصلاة القادمة') : null,
                      trailing: Text(
                        _time(context, times[i].$2),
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
                      DropdownMenuItem(value: m.key, child: Text(m.value.$1)),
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
            );
          },
        ),
      ),
    );
  }
}
