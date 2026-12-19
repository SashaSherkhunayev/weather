import 'dart:async';

import 'package:flutter/material.dart';

import '../data/weather_service.dart';
import '../domain/weather_models.dart';
import 'widgets/city_suggestions.dart';
import 'widgets/current_weather_card.dart';
import 'widgets/forecast_list.dart';
import 'widgets/weather_details.dart';
import 'widgets/weather_search_field.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key, this.service});

  final WeatherService? service;

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  late final WeatherService _service;
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  WeatherData? _weather;
  List<City> _suggestions = [];
  bool _isLoadingWeather = false;
  bool _isSearchingCities = false;
  bool _showSuggestions = false;
  String? _error;
  String? _suggestionError;
  int _suggestionRequest = 0;
  int _weatherRequest = 0;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? WeatherService();
    unawaited(_loadInitialWeather());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadInitialWeather() async {
    try {
      final cities = await _service.searchCities('Москва');
      if (!mounted) return;
      if (_controller.text.trim().isNotEmpty) return;
      if (cities.isEmpty) {
        setState(() => _error = 'Не удалось найти город для загрузки погоды.');
        return;
      }
      await _selectCity(cities.first);
    } on WeatherException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'Не удалось загрузить погоду. Проверьте интернет.',
        );
      }
    }
  }

  void _onQueryChanged(String query) {
    _debounce?.cancel();
    final request = ++_suggestionRequest;
    setState(() {
      _suggestions = [];
      _suggestionError = null;
      _showSuggestions = query.trim().isNotEmpty;
      _isSearchingCities = false;
    });

    if (query.trim().isEmpty) return;
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => _loadSuggestions(query.trim(), request),
    );
  }

  Future<void> _loadSuggestions(String query, int request) async {
    setState(() => _isSearchingCities = true);
    try {
      final suggestions = await _service.searchCities(query);
      if (!mounted || request != _suggestionRequest) return;
      setState(() {
        _suggestions = suggestions;
        _suggestionError = suggestions.isEmpty ? 'Город не найден' : null;
      });
    } on WeatherException catch (error) {
      if (!mounted || request != _suggestionRequest) return;
      setState(() => _suggestionError = error.message);
    } catch (_) {
      if (!mounted || request != _suggestionRequest) return;
      setState(() => _suggestionError = 'Не удалось выполнить поиск городов.');
    } finally {
      if (mounted && request == _suggestionRequest) {
        setState(() => _isSearchingCities = false);
      }
    }
  }

  Future<void> _selectCity(City city) async {
    _debounce?.cancel();
    ++_suggestionRequest;
    final request = ++_weatherRequest;
    _focusNode.unfocus();
    setState(() {
      _showSuggestions = false;
      _isSearchingCities = false;
      _suggestionError = null;
      _isLoadingWeather = true;
      _error = null;
      _controller.text = city.name;
    });

    try {
      final weather = await _service.getWeather(city);
      if (!mounted || request != _weatherRequest) return;
      setState(() => _weather = weather);
    } on WeatherException catch (error) {
      if (mounted && request == _weatherRequest) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted && request == _weatherRequest) {
        setState(
          () => _error = 'Не удалось загрузить погоду. Проверьте интернет.',
        );
      }
    } finally {
      if (mounted && request == _weatherRequest) {
        setState(() => _isLoadingWeather = false);
      }
    }
  }

  Future<void> _submitQuery() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    _debounce?.cancel();
    ++_suggestionRequest;
    final request = ++_weatherRequest;
    setState(() {
      _showSuggestions = false;
      _isSearchingCities = false;
      _isLoadingWeather = true;
      _error = null;
    });

    try {
      final cities = await _service.searchCities(query);
      if (!mounted || request != _weatherRequest) return;
      if (cities.isEmpty) {
        setState(() {
          _isLoadingWeather = false;
          _error = 'Город не найден. Выберите город из подсказок.';
        });
        return;
      }
      await _selectCity(cities.first);
    } on WeatherException catch (error) {
      if (mounted && request == _weatherRequest) {
        setState(() {
          _isLoadingWeather = false;
          _error = error.message;
        });
      }
    } catch (_) {
      if (mounted && request == _weatherRequest) {
        setState(() {
          _isLoadingWeather = false;
          _error = 'Не удалось загрузить погоду. Проверьте интернет.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildHeader(),
                      const SizedBox(height: 24),
                      WeatherSearchField(
                        controller: _controller,
                        focusNode: _focusNode,
                        isLoading: _isLoadingWeather || _isSearchingCities,
                        onChanged: _onQueryChanged,
                        onSubmitted: (_) => _submitQuery(),
                      ),
                      if (_showSuggestions) ...[
                        const SizedBox(height: 8),
                        CitySuggestions(
                          cities: _suggestions,
                          isLoading: _isSearchingCities,
                          error: _suggestionError,
                          onSelected: _selectCity,
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 14),
                        _buildError(_error!),
                      ],
                      if (_isLoadingWeather && _weather == null) ...[
                        const SizedBox(height: 72),
                        const Center(child: CircularProgressIndicator()),
                      ] else if (_weather != null) ...[
                        const SizedBox(height: 24),
                        CurrentWeatherCard(weather: _weather!),
                        const SizedBox(height: 20),
                        WeatherDetails(weather: _weather!),
                        const SizedBox(height: 28),
                        ForecastList(forecast: _weather!.forecast),
                      ] else if (!_isLoadingWeather && _error == null) ...[
                        const SizedBox(height: 64),
                        const Center(
                          child: Text(
                            'Введите название города, чтобы узнать погоду',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFF9BA5BB)),
                          ),
                        ),
                      ],
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF202A41),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.cloud_rounded, color: Color(0xFFA8BDFF)),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ПОГОДА',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9BA5BB),
              ),
            ),
            SizedBox(height: 3),
            Text(
              'За окном',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const Spacer(),
        if (_isLoadingWeather || _isSearchingCities)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
      ],
    );
  }

  Widget _buildError(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF3B222B),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: const TextStyle(color: Color(0xFFFFB8BE))),
    );
  }
}
