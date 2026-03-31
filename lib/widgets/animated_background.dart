import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../utils/weather_utils.dart';

class AnimatedBackground extends StatelessWidget {
  final int weatherCode;

  const AnimatedBackground({
    super.key,
    required this.weatherCode,
  });

  @override
  Widget build(BuildContext context) {
    final gradientColors = WeatherUtils.getGradient(weatherCode);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Layer 1: Gradient nền (luôn hiển thị, fallback nếu Lottie lỗi)
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors,
            ),
          ),
        ),

        // Layer 2: Lottie animation
        Positioned.fill(
          child: Opacity(
            opacity: 0.55,
            child: Lottie.asset(
              WeatherUtils.getLottieAsset(weatherCode),
              fit: BoxFit.cover,
              repeat: true,
              animate: true,
              errorBuilder: (context, error, stackTrace) {
                // Nếu file Lottie chưa có → không hiện gì
                // Gradient ở Layer 1 vẫn hiển thị
                return const SizedBox.shrink();
              },
            ),
          ),
        ),

        // Layer 3: Overlay gradient tối giúp đọc text rõ hơn
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.05),
                Colors.black.withOpacity(0.15),
                Colors.black.withOpacity(0.35),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}