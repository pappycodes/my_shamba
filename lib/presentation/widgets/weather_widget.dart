import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/weather_entity.dart';
import '../../domain/repositories/weather_repository.dart';
import '../../injection_container.dart';
import '../../core/theme/app_theme.dart';
import '../screens/farm_setup_screen.dart';

class WeatherWidget extends StatefulWidget {
  final String ward;

  const WeatherWidget({super.key, required this.ward});

  @override
  State<WeatherWidget> createState() => _WeatherWidgetState();
}

class _WeatherWidgetState extends State<WeatherWidget> {
  WeatherEntity? _weather;
  bool _isLoading = true;
  String? _error;
  String _currentWard = 'Your Farm';
  String? _currentCounty;

  @override
  void initState() {
    super.initState();
    _currentWard = widget.ward;
    _fetchWeather();
  }

  @override
  void didUpdateWidget(covariant WeatherWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ward != widget.ward) {
      _currentWard = widget.ward;
      _fetchWeather();
    }
  }

  Future<void> _fetchWeather() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final savedWard = prefs.getString('saved_ward');
    final savedCounty = prefs.getString('saved_county');

    if ((_currentWard == 'Your Farm' || _currentWard.isEmpty) && savedWard != null && savedWard.isNotEmpty) {
      _currentWard = savedWard;
    }
    _currentCounty = savedCounty;

    final repo = sl<WeatherRepository>();
    final result = await repo.getWeather(_currentWard);
    
    if (mounted) {
      setState(() {
        _isLoading = false;
        result.fold(
          (failure) => _error = failure.message,
          (weather) => _weather = weather,
        );
      });
    }
  }

  Future<void> _changeLocation() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const FarmSetupScreen(ownerId: 'guest', isModal: true),
      ),
    );

    if (result != null && result.isNotEmpty) {
      setState(() {
        _currentWard = result;
      });
      _fetchWeather();
    }
  }

  IconData _getWeatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code >= 1 && code <= 3) return Icons.cloud_queue_rounded;
    if (code >= 45 && code <= 48) return Icons.water;
    if (code >= 51 && code <= 67) return Icons.water_drop;
    if (code >= 71 && code <= 82) return Icons.ac_unit;
    if (code >= 95) return Icons.thunderstorm;
    return Icons.cloud;
  }

  String _getWeatherCondition(int code) {
    if (code == 0) return 'Clear Sky';
    if (code == 1) return 'Mainly Clear';
    if (code == 2) return 'Partly Cloudy';
    if (code == 3) return 'Overcast';
    if (code >= 45 && code <= 48) return 'Fog';
    if (code >= 51 && code <= 55) return 'Drizzle';
    if (code >= 61 && code <= 67) return 'Rain';
    if (code >= 71 && code <= 82) return 'Snow';
    if (code >= 95) return 'Thunderstorm';
    return 'Cloudy';
  }

  void _showWeeklyForecast(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '7-Day Forecast',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _weather!.dailyForecast.length,
                  itemBuilder: (context, index) {
                    final daily = _weather!.dailyForecast[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 100,
                            child: Text(
                              index == 0 ? 'Today' : DateFormat('EEEE').format(daily.date),
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Row(
                            children: [
                              Icon(_getWeatherIcon(daily.weatherCode), color: Colors.blueAccent),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 100,
                                child: Text(
                                  _getWeatherCondition(daily.weatherCode),
                                  style: const TextStyle(color: AppTheme.textSecondary),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${daily.maxTemp.round()}° / ${daily.minTemp.round()}°',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _weather == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
        child: Text('Could not load weather: $_error', style: TextStyle(color: Colors.red.shade700)),
      );
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isNarrow = screenWidth < 360;

    return GestureDetector(
      onTap: () => _showWeeklyForecast(context),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isNarrow ? 10 : 13),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E88E5).withValues(alpha: 0.85),
              const Color(0xFF039BE5).withValues(alpha: 0.68),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.25),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          Text(
                            _currentWard,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isNarrow ? 16 : 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          InkWell(
                            onTap: _changeLocation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(60),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.location_on, color: Colors.white, size: 11),
                                  SizedBox(width: 2),
                                  Text(
                                    'Set Location',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_currentCounty != null && _currentCounty!.isNotEmpty) ...[
                        Text(
                          '${_currentCounty!} County',
                          style: TextStyle(
                            color: Colors.white.withAlpha(220),
                            fontSize: isNarrow ? 10 : 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            _getWeatherCondition(_weather!.weatherCode),
                            style: TextStyle(
                              color: Colors.white.withAlpha(200),
                              fontSize: isNarrow ? 12 : 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${_weather!.temperature.toStringAsFixed(1)}°C',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isNarrow ? 22 : 26,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _getWeatherIcon(_weather!.weatherCode),
                  size: isNarrow ? 36 : 42,
                  color: Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              height: 1,
              width: double.infinity,
              color: Colors.white.withAlpha(40),
            ),
            const SizedBox(height: 8),
            // 24-Hour Forecast
            SizedBox(
              height: 54,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _weather!.hourlyForecast.length,
                itemBuilder: (context, index) {
                  final hourly = _weather!.hourlyForecast[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 14.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          index == 0 ? 'Now' : DateFormat('HH:mm').format(hourly.time),
                          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
                        ),
                        Icon(
                          _getWeatherIcon(hourly.weatherCode),
                          color: Colors.white,
                          size: 16,
                        ),
                        Text(
                          '${hourly.temperature.round()}°',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(35),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.white, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _weather!.actionHint,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
