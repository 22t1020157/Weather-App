import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/weather_utils.dart';
import '../widgets/app_drawer.dart';
import '../widgets/animated_background.dart';

class HomeScreen extends StatefulWidget {
  final UserModel user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WeatherService _weatherService = WeatherService();

  WeatherData? _weather;
  bool _isLoading = true;
  String _error = '';

  double _lat = 21.0285;
  double _lon = 105.8542;
  String _city = 'Hà Nội';
  String _country = 'Việt Nam';

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final data = await _weatherService.getWeather(
        _lat, _lon, _city, _country,
      );

      if (mounted) {
        if (data != null) {
          setState(() {
            _weather = data;
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = 'Không thể lấy dữ liệu thời tiết';
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Lỗi kết nối: $e';
          _isLoading = false;
        });
      }
    }
  }

  void _selectCity(CitySearchResult city) {
    _lat = city.latitude;
    _lon = city.longitude;
    _city = city.name;
    _country = city.country;
    _fetchWeather();
  }

  // ===== DIALOG TÌM KIẾM =====
  void _showSearch() {
    final ctrl = TextEditingController();
    List<CitySearchResult> results = [];
    bool searching = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          Future<void> doSearch() async {
            if (ctrl.text.trim().isEmpty) return;
            setS(() => searching = true);
            final r =
                await _weatherService.searchCity(ctrl.text.trim());
            setS(() {
              results = r;
              searching = false;
            });
          }

          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Row(
              children: [
                Icon(Icons.search, color: Colors.blue),
                SizedBox(width: 8),
                Text('Tìm thành phố'),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: ctrl,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'VD: Tokyo, London, Đà Nẵng...',
                      prefixIcon: const Icon(Icons.location_city),
                      suffixIcon: searching
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : IconButton(
                              icon: const Icon(Icons.search),
                              onPressed: doSearch,
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (_) => doSearch(),
                  ),
                  const SizedBox(height: 12),
                  if (results.isNotEmpty)
                    ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: results.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final c = results[i];
                          return ListTile(
                            leading: const Icon(
                              Icons.location_on,
                              color: Colors.blue,
                            ),
                            title: Text(c.name),
                            subtitle: Text(
                              c.displayName,
                              style: const TextStyle(fontSize: 12),
                            ),
                            dense: true,
                            onTap: () {
                              Navigator.pop(ctx);
                              _selectCity(c);
                            },
                          );
                        },
                      ),
                    ),
                  if (results.isEmpty &&
                      !searching &&
                      ctrl.text.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        'Không tìm thấy kết quả.\nThử từ khoá khác.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ===== BUILD =====
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: AppDrawer(user: widget.user),
      body: Stack(
        children: [
          // ===== LAYER 1: ANIMATED BACKGROUND =====
          AnimatedBackground(
            weatherCode: _weather?.weatherCode ?? 0,
          ),

          // ===== LAYER 2: NỘI DUNG =====
          SafeArea(
            child: Column(
              children: [
                // ===== APP BAR TUỲ CHỈNH =====
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4, vertical: 4),
                  child: Row(
                    children: [
                      Builder(
                        builder: (c) => IconButton(
                          icon: const Icon(Icons.menu,
                              color: Colors.white, size: 28),
                          onPressed: () =>
                              Scaffold.of(c).openDrawer(),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              _city,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (_weather != null)
                              Text(
                                _country,
                                style: TextStyle(
                                  color: Colors.white
                                      .withOpacity(0.7),
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search,
                            color: Colors.white, size: 28),
                        onPressed: _showSearch,
                      ),
                    ],
                  ),
                ),

                // ===== NỘI DUNG CHÍNH =====
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                          ),
                        )
                      : _error.isNotEmpty
                          ? _buildError()
                          : RefreshIndicator(
                              onRefresh: _fetchWeather,
                              color: Colors.white,
                              backgroundColor: Colors.blue,
                              child: _buildContent(),
                            ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== ERROR VIEW =====
  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 80,
              color: Colors.white.withOpacity(0.7),
            ),
            const SizedBox(height: 16),
            Text(
              _error,
              style: const TextStyle(
                  color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchWeather,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== MAIN CONTENT =====
  Widget _buildContent() {
    final w = _weather!;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          _buildCurrentWeather(w),
          const SizedBox(height: 24),
          _buildDetailsCard(w),
          const SizedBox(height: 24),
          _buildSunriseSunset(w),
          const SizedBox(height: 24),
          _buildForecast(w),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // ===== THỜI TIẾT HIỆN TẠI =====
  Widget _buildCurrentWeather(WeatherData w) {
    return Column(
      children: [
        Icon(
          WeatherUtils.getIcon(w.weatherCode),
          size: 110,
          color: Colors.white,
        ),
        const SizedBox(height: 4),
        Text(
          '${w.temperature.round()}°',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 80,
            fontWeight: FontWeight.w100,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          WeatherUtils.getDescription(w.weatherCode),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Cảm giác như ${w.apparentTemperature.round()}°C',
          style: TextStyle(
            color: Colors.white.withOpacity(0.65),
            fontSize: 14,
          ),
        ),
        if (w.dailyForecasts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'H: ${w.dailyForecasts[0].tempMax.round()}°  '
            'L: ${w.dailyForecasts[0].tempMin.round()}°',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ],
    );
  }

  // ===== CHI TIẾT =====
  Widget _buildDetailsCard(WeatherData w) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _detailCol(
            Icons.water_drop_outlined,
            '${w.humidity}%',
            'Độ ẩm',
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withOpacity(0.3),
          ),
          _detailCol(
            Icons.air_rounded,
            '${w.windSpeed.round()} km/h',
            'Gió',
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withOpacity(0.3),
          ),
          _detailCol(
            Icons.thermostat_rounded,
            '${w.apparentTemperature.round()}°C',
            'Cảm giác',
          ),
        ],
      ),
    );
  }

  Widget _detailCol(IconData icon, String val, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 26),
        const SizedBox(height: 8),
        Text(
          val,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.65),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ===== SUNRISE / SUNSET =====
  Widget _buildSunriseSunset(WeatherData w) {
    if (w.dailyForecasts.isEmpty) return const SizedBox();
    final today = w.dailyForecasts[0];
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_sunny_outlined,
                  color: Colors.amber, size: 22),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mặt trời mọc',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    WeatherUtils.formatTime(today.sunrise),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.nights_stay_outlined,
                  color: Colors.orangeAccent, size: 22),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Mặt trời lặn',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 11,
                    ),
                  ),
                  Text(
                    WeatherUtils.formatTime(today.sunset),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===== DỰ BÁO 7 NGÀY =====
  Widget _buildForecast(WeatherData w) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_month_rounded,
              color: Colors.white.withOpacity(0.8),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'DỰ BÁO 7 NGÀY',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...w.dailyForecasts.map((f) => _forecastRow(f)),
      ],
    );
  }

  Widget _forecastRow(DailyForecast f) {
    final now = DateTime.now();
    final isToday = f.date.year == now.year &&
        f.date.month == now.month &&
        f.date.day == now.day;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(
          horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color:
            Colors.white.withOpacity(isToday ? 0.22 : 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              isToday
                  ? 'Hôm nay'
                  : WeatherUtils.getDayOfWeek(f.date.weekday),
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight:
                    isToday ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          SizedBox(
            width: 42,
            child: Text(
              WeatherUtils.formatDate(f.date),
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 12,
              ),
            ),
          ),
          Icon(
            WeatherUtils.getIcon(f.weatherCode),
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 44,
            child: Text(
              f.precipitation > 0
                  ? '${f.precipitation}mm'
                  : '',
              style: TextStyle(
                color: Colors.lightBlue.shade100,
                fontSize: 11,
              ),
            ),
          ),
          const Spacer(),
          Text(
            '${f.tempMin.round()}°',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          Container(
            width: 50,
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              gradient: LinearGradient(
                colors: [
                  Colors.blue.shade200,
                  _tempColor(f.tempMax),
                ],
              ),
            ),
          ),
          Text(
            '${f.tempMax.round()}°',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _tempColor(double t) {
    if (t <= 0) return Colors.lightBlue.shade200;
    if (t <= 15) return Colors.cyan;
    if (t <= 25) return Colors.greenAccent;
    if (t <= 35) return Colors.orange;
    return Colors.redAccent;
  }
}