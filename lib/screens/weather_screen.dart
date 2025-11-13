import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:firstproject/constants/app_colors.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:geocoding/geocoding.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController _cityController = TextEditingController();
  String? temperature;
  String? description;
  String? cityName;
  bool isLoading = false;

  final String apiKey = '4c45c73ba29417912ff86c7d384a8c34';

  @override
  void initState() {
    super.initState();
    _fetchWeatherByLocation(); // Automatically fetch local weather
  }

  Future<void> _fetchWeatherByLocation() async {
    setState(() => isLoading = true);

    var status = await Permission.location.request();

    if (status.isGranted) {
      try {
        final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );

        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          final city = placemarks[0].locality;
          if (city != null && city.isNotEmpty) {
            await fetchWeather(city);
          } else {
            await fetchWeatherByCoords(position.latitude, position.longitude);
          }
        } else {
          await fetchWeatherByCoords(position.latitude, position.longitude);
        }
      } catch (e) {
        setState(() {
          cityName = 'Error getting location or weather 😢';
          isLoading = false;
        });
      }
    } else if (status.isDenied) {
      setState(() {
        cityName = 'Location permission denied ❌';
        isLoading = false;
      });
    } else if (status.isPermanentlyDenied) {
      setState(() {
        cityName = 'Location permission permanently denied 😞';
        isLoading = false;
      });
      openAppSettings();
    }
  }

  Future<void> fetchWeatherByCoords(double lat, double lon) async {
    final url =
        'https://api.openweathermap.org/data/2.5/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric';

    await _fetchWeather(url);
  }

  Future<void> fetchWeather(String city) async {
    final url =
        'https://api.openweathermap.org/data/2.5/weather?q=${city.trim()}&appid=$apiKey&units=metric';
    await _fetchWeather(url);
  }

  Future<void> _fetchWeather(String url) async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          cityName = data['name'];
          temperature = data['main']['temp'].toString();
          description = data['weather'][0]['description'];
        });
      } else {
        setState(() {
          cityName = 'City not found 😢';
          temperature = null;
          description = null;
        });
      }
    } catch (e) {
      setState(() {
        cityName = 'Error fetching data ⚠️';
        temperature = null;
        description = null;
      });
    } finally {
      setState(() => isLoading = false);
    }
  }

  String getWeatherEmoji(String desc) {
    desc = desc.toLowerCase();
    if (desc.contains('clear')) return '☀️';
    if (desc.contains('cloud')) return '☁️';
    if (desc.contains('rain')) return '🌧️';
    if (desc.contains('thunder')) return '⛈️';
    if (desc.contains('snow')) return '❄️';
    if (desc.contains('mist') || desc.contains('fog')) return '🌫️';
    if (desc.contains('drizzle')) return '🌦️';
    return '🌤️';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Weather', style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryPurple,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: AppColors.white),
            onPressed: _fetchWeatherByLocation,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: 'Enter City Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () {
                    if (_cityController.text.trim().isNotEmpty) {
                      fetchWeather(_cityController.text);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (isLoading)
              const CircularProgressIndicator()
            else if (cityName != null)
              Column(
                children: [
                  Text(
                    cityName!,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (temperature != null)
                    Text(
                      '$temperature°C',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryPurple,
                      ),
                    ),
                  const SizedBox(height: 8),
                  if (description != null)
                    Text(
                      '${description!.toUpperCase()} ${getWeatherEmoji(description!)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              )
            else
              const Text(
                'Enter a city name or enable location 🌤️',
                style: TextStyle(fontSize: 18),
              ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDetail({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primaryPurple, size: 24),
            const SizedBox(width: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.darkGray,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildHourlyForecast({
    required String hour,
    required IconData icon,
    required String temp,
  }) {
    return Container(
      margin: const EdgeInsets.only(right: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            hour,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.mediumGray,
            ),
          ),
          const SizedBox(height: 8),
          Icon(icon, color: AppColors.primaryPurple, size: 24),
          const SizedBox(height: 8),
          Text(
            temp,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}