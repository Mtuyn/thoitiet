import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _weatherService = WeatherService('4fe2307c7a51c1ef155ee110d62f770c');
  Weather? _weather;
  bool _isLoading = false;
  bool _isCelsius = true;
  List<String> _history = [];
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load cài đặt và lịch sử từ máy
  _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _history = prefs.getStringList('history') ?? [];
      _isCelsius = prefs.getBool('isCelsius') ?? true;
    });
  }

  _fetchWeather(String cityName) async {
    if (cityName.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final weather = await _weatherService.getWeather(cityName);
      setState(() {
        _weather = weather;
        _isLoading = false;
        if (!_history.contains(cityName)) {
          _history.insert(0, cityName);
          if (_history.length > 5) _history.removeLast();
        }
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('history', _history);
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar("Không tìm thấy thành phố: $cityName");
    }
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
  }

  // Logic đổi màu nền theo thời tiết
 List<Color> _getBackgroundColors() {
  if (_weather == null) return [const Color(0xFF2c3e50), const Color(0xFF000000)];
  
  // Chuyển về chữ thường để so sánh chính xác
  switch (_weather!.mainCondition.toLowerCase()) {
    case 'clouds': 
      return [const Color(0xFF757f9a), const Color(0xFFd7dde8)]; // Màu mây xám
    case 'rain': 
    case 'drizzle':
    case 'shower rain':
      return [const Color(0xFF000046), const Color(0xFF1cb5e0)]; // Màu mưa xanh đậm
    case 'clear': 
      return [const Color(0xFF2980b9), const Color(0xFF6dd5ed)]; // Màu nắng xanh sáng
    case 'thunderstorm':
      return [const Color(0xFF141E30), const Color(0xFF243B55)]; // Màu dông bão tím đen
    case 'snow':
      return [const Color(0xFF83a4d4), const Color(0xFFb6fbff)]; // Màu tuyết trắng xanh
    case 'mist':
    case 'smoke':
    case 'haze':
    case 'fog':
      return [const Color(0xFF606c88), const Color(0xFF3f4c6b)]; // Màu sương mù
    default: 
      return [const Color(0xFF1e3c72), const Color(0xFF2a5298)]; // Màu mặc định
  }
}

  String _formatTemp(double temp) {
    if (_isCelsius) return "${temp.round()}°C";
    return "${((temp * 9 / 5) + 32).round()}°F";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, title: const Text("WEATHER")),
      drawer: _buildDrawer(),
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(colors: _getBackgroundColors(), begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Column(
            children: [
              _buildSearchSection(),
              if (_isLoading) const Expanded(child: Center(child: CircularProgressIndicator(color: Colors.white))),
              if (_weather != null && !_isLoading) _buildWeatherHero(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SearchBar(
        controller: _searchController,
        hintText: "Tìm kiếm thành phố...",
        leading: const Icon(Icons.search),
        onSubmitted: (value) => _fetchWeather(value),
        backgroundColor: MaterialStateProperty.all(Colors.white.withOpacity(0.2)),
        textStyle: MaterialStateProperty.all(const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildWeatherHero() {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text(_weather!.cityName, style: const TextStyle(fontSize: 45, fontWeight: FontWeight.bold, color: Colors.white)),
            Text(DateFormat('EEEE, d MMMM').format(DateTime.now()), style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            Text(_formatTemp(_weather!.temperature), style: const TextStyle(fontSize: 90, fontWeight: FontWeight.w100, color: Colors.white)),
            Text(_weather!.description.toUpperCase(), style: const TextStyle(letterSpacing: 3, color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            _buildDetailGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailGrid() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(30), border: Border.all(color: Colors.white24)),
      child: Wrap(
        runSpacing: 20, spacing: 40,
        alignment: WrapAlignment.center,
        children: [
          _statItem(Icons.thermostat, "Cảm giác", _formatTemp(_weather!.feelsLike)),
          _statItem(Icons.water_drop, "Độ ẩm", "${_weather!.humidity}%"),
          _statItem(Icons.air, "Gió", "${_weather!.windSpeed} m/s"),
          _statItem(Icons.wb_sunny, "Bình minh", DateFormat('HH:mm').format(_weather!.sunrise)),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: const Color(0xFF1a1a1a),
      child: Column(
        children: [
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.blueGrey),
            accountName: Text("Đặng Thị Minh Tuyền"),
            accountEmail: Text("22T1020792"),
            currentAccountPicture: CircleAvatar(child: Icon(Icons.cloud)),
          ),
          ListTile(
            title: const Text("Đơn vị Celsius (°C)", style: TextStyle(color: Colors.white)),
            trailing: Switch(value: _isCelsius, onChanged: (v) async {
              setState(() => _isCelsius = v);
              (await SharedPreferences.getInstance()).setBool('isCelsius', v);
            }),
          ),
          const Divider(color: Colors.white10),
          const Padding(padding: EdgeInsets.all(16), child: Text("LỊCH SỬ GẦN ĐÂY", style: TextStyle(color: Colors.cyan))),
          ..._history.map((city) => ListTile(
            leading: const Icon(Icons.history, color: Colors.white38),
            title: Text(city, style: const TextStyle(color: Colors.white)),
            onTap: () { Navigator.pop(context); _fetchWeather(city); },
          )),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.info, color: Colors.white),
            title: const Text("Thông tin", style: TextStyle(color: Colors.white)),
            onTap: () => showAboutDialog(context: context, applicationName: "Weather", children: [const Text("Họ tên: Đặng Thị Minh Tuyền\nLớp: CNTT-K46A")]),
          )
        ],
      ),
    );
  }
}