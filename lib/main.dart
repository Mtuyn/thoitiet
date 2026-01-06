import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/weather_screen.dart';

void main() {
  // Đảm bảo các dịch vụ hệ thống đã sẵn sàng
  WidgetsFlutterBinding.ensureInitialized();
  
  // Chỉnh thanh trạng thái (status bar) trong suốt để app đẹp hơn
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  runApp(const MyWeatherApp());
}

class MyWeatherApp extends StatelessWidget {
  const MyWeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Tắt nhãn "Debug" ở góc màn hình
      debugShowCheckedModeBanner: false,
      
      title: 'Gemini Weather App',
      
      // Cấu hình Theme chung cho toàn bộ App
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
        fontFamily: 'Roboto', // Bạn có thể thêm font tùy thích vào pubspec.yaml
      ),
      
      // Gọi màn hình chính mà chúng ta đã làm ở bước trước
      home: WeatherScreen(),
    );
  }
}