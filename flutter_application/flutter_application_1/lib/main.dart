import 'package:flutter/material.dart';

import 'data/iran_cities.dart';
import 'services/weather_service.dart';

// رنگ‌های اصلی برنامه
const backgroundColor = Color(0xFFF9FAFB);
const textColor = Color(0xFF202731);
const grayColor = Color(0xFF75808B);
const borderColor = Color(0xFFE7EAED);
const blueColor = Color(0xFF346D87);

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'هواشناسی ایران', home: const WeatherPage());
  }
}

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  final WeatherService weatherService = WeatherService();
  int requestGeneration = 0;
  // اطلاعاتی که در همین یک صفحه استفاده می‌کنیم
  IranCity selectedCity = iranCities.first;
  WeatherForecast? weather;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    getWeather();
  }

  @override
  void dispose() {
    requestGeneration++;
    weatherService.dispose();
    super.dispose();
  }

  // ۱. درخواست آب‌وهوا از اینترنت
  Future<void> getWeather() async {
    final city = selectedCity;
    final request = ++requestGeneration;

    setState(() {
      loading = true;
      error = null;
      weather = null;
    });

    try {
      final result = await weatherService.getForecast(city);
      if (!mounted || request != requestGeneration) return;

      setState(() {
        weather = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted || request != requestGeneration) return;
      setState(() {
        error = 'دریافت آب‌وهوا انجام نشد. اتصال اینترنت را بررسی کن.';
        loading = false;
      });
    }
  }

  // ۲. ساخت ظاهر تک‌صفحه‌ای
  @override
  Widget build(BuildContext context) {
    final current = weather?.current;
    final days = weather?.days ?? const <ForecastDay>[];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.cloud_outlined, color: blueColor),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'هواشناسی ایران',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: loading ? null : getWeather,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 50),
                const Text(
                  'آب‌وهوای شهر تو',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'وضعیت الان و سه روز آینده، در یک نگاه.',
                  style: TextStyle(color: grayColor),
                ),
                const SizedBox(height: 28),

                // با انتخاب شهر، دوباره API درخواست می‌شود
                DropdownButtonFormField<IranCity>(
                  key: ValueKey(selectedCity.name),
                  initialValue: selectedCity,
                  isExpanded: true,
                  menuMaxHeight: 380,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: blueColor,
                  ),
                  decoration: InputDecoration(
                    labelText: 'انتخاب شهر ایران',
                    prefixIcon: const Icon(
                      Icons.location_on_outlined,
                      color: grayColor,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: const BorderSide(color: borderColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    for (final city in iranCities)
                      DropdownMenuItem(
                        value: city,
                        child: Text(
                          '${city.name} · ${city.province}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (city) {
                    selectedCity = city!;
                    getWeather();
                  },
                ),

                if (loading) ...[
                  const SizedBox(height: 90),
                  const Center(
                    child: CircularProgressIndicator(color: blueColor),
                  ),
                ] else if (error != null) ...[
                  const SizedBox(height: 36),
                  Text(error!, style: const TextStyle(color: textColor)),
                  TextButton(
                    onPressed: getWeather,
                    child: const Text('تلاش دوباره'),
                  ),
                ] else if (current != null) ...[
                  const SizedBox(height: 36),

                  // نمایش آب‌وهوای فعلی
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: borderColor),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedCity.name,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ایران · ${selectedCity.province} · ساعت ${current.updated.hour.toString().padLeft(2, '0')}:${current.updated.minute.toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: grayColor,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${current.temperature.round()}°',
                                style: const TextStyle(
                                  fontSize: 84,
                                  height: 1,
                                  fontWeight: FontWeight.w500,
                                  color: textColor,
                                ),
                              ),
                            ),
                            weatherIcon(current.code, 86, isDay: current.isDay),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          weatherDescription(current.code),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'دمای احساسی ${current.feelsLike.round()} درجه',
                          style: const TextStyle(color: grayColor),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),
                  const Text(
                    'جزئیات امروز',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: detailBox(
                          Icons.water_drop_outlined,
                          'رطوبت',
                          '${current.humidity}٪',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: detailBox(
                          Icons.air_rounded,
                          'سرعت باد',
                          '${current.windKph.round()} km/h',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 44),
                  const Text(
                    'سه روز آینده',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: borderColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < days.length; i++) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              color: borderColor,
                              indent: 18,
                              endIndent: 18,
                            ),
                          forecastRow(days[i], i),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ۳. این سه تابع فقط برای مرتب ماندن ظاهر صفحه هستند
  Widget weatherIcon(int code, double size, {bool isDay = true}) {
    IconData icon;
    if (code == 0 || code == 1) {
      icon = isDay ? Icons.wb_sunny_outlined : Icons.nightlight_round;
    } else if (code == 2 || code == 3) {
      icon = Icons.cloud_outlined;
    } else if (code == 45 || code == 48) {
      icon = Icons.blur_on;
    } else if ([71, 73, 75, 77, 85, 86].contains(code)) {
      icon = Icons.ac_unit_rounded;
    } else if ([95, 96, 99].contains(code)) {
      icon = Icons.thunderstorm_outlined;
    } else {
      icon = Icons.water_drop_outlined;
    }
    return Icon(icon, size: size, color: blueColor);
  }

  Widget detailBox(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: blueColor),
          const SizedBox(height: 20),
          Text(title, style: const TextStyle(color: grayColor, fontSize: 12)),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: textColor,
              fontSize: 21,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget forecastRow(ForecastDay forecast, int index) {
    const weekdays = [
      'دوشنبه',
      'سه‌شنبه',
      'چهارشنبه',
      'پنجشنبه',
      'جمعه',
      'شنبه',
      'یکشنبه',
    ];
    final name = index == 0 ? 'امروز' : weekdays[forecast.date.weekday - 1];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          weatherIcon(forecast.code, 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${weatherDescription(forecast.code)} · بارش ${forecast.rainChance == null ? 'نامشخص' : '${forecast.rainChance}٪'}',
                  maxLines: 2,
                  style: const TextStyle(color: grayColor, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${forecast.high.round()}°',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
              Text(
                '${forecast.low.round()}°',
                style: const TextStyle(color: grayColor),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
