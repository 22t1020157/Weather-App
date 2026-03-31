import 'package:flutter/material.dart';

class WeatherUtils {
  // ===== LOTTIE ASSET MAPPING (MỚI) =====
  static String getLottieAsset(int code) {
    if (code <= 1) return 'assets/animations/sunny.json';
    if (code <= 3) return 'assets/animations/cloudy.json';
    if (code <= 48) return 'assets/animations/foggy.json';
    if (code <= 67) return 'assets/animations/rainy.json';
    if (code <= 77) return 'assets/animations/snowy.json';
    if (code <= 82) return 'assets/animations/rainy.json';
    if (code <= 86) return 'assets/animations/snowy.json';
    return 'assets/animations/stormy.json';
  }

  static String getDescription(int code) {
    switch (code) {
      case 0:
        return 'Trời quang đãng';
      case 1:
        return 'Chủ yếu quang đãng';
      case 2:
        return 'Có mây rải rác';
      case 3:
        return 'Nhiều mây';
      case 45:
      case 48:
        return 'Sương mù';
      case 51:
      case 53:
      case 55:
        return 'Mưa phùn';
      case 56:
      case 57:
        return 'Mưa phùn đóng băng';
      case 61:
        return 'Mưa nhẹ';
      case 63:
        return 'Mưa vừa';
      case 65:
        return 'Mưa to';
      case 66:
      case 67:
        return 'Mưa đóng băng';
      case 71:
      case 73:
      case 75:
        return 'Tuyết rơi';
      case 77:
        return 'Hạt tuyết';
      case 80:
        return 'Mưa rào nhẹ';
      case 81:
        return 'Mưa rào vừa';
      case 82:
        return 'Mưa rào to';
      case 85:
      case 86:
        return 'Mưa tuyết';
      case 95:
        return 'Giông bão';
      case 96:
      case 99:
        return 'Giông kèm mưa đá';
      default:
        return 'Không xác định';
    }
  }

  static IconData getIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 2) return Icons.cloud_queue_rounded;
    if (code <= 3) return Icons.cloud_rounded;
    if (code <= 48) return Icons.foggy;
    if (code <= 57) return Icons.grain_rounded;
    if (code <= 67) return Icons.water_drop_rounded;
    if (code <= 77) return Icons.ac_unit_rounded;
    if (code <= 82) return Icons.beach_access_rounded;
    if (code <= 86) return Icons.ac_unit_rounded;
    return Icons.flash_on_rounded;
  }

  static List<Color> getGradient(int code) {
    if (code == 0) {
      return [
        const Color(0xFF1976D2),
        const Color(0xFF42A5F5),
        const Color(0xFF90CAF9),
      ];
    }
    if (code <= 3) {
      return [
        const Color(0xFF455A64),
        const Color(0xFF78909C),
        const Color(0xFFB0BEC5),
      ];
    }
    if (code <= 48) {
      return [
        const Color(0xFF546E7A),
        const Color(0xFF78909C),
        const Color(0xFFCFD8DC),
      ];
    }
    if (code <= 67) {
      return [
        const Color(0xFF0D47A1),
        const Color(0xFF1565C0),
        const Color(0xFF42A5F5),
      ];
    }
    if (code <= 77) {
      return [
        const Color(0xFF4FC3F7),
        const Color(0xFF81D4FA),
        const Color(0xFFE1F5FE),
      ];
    }
    if (code <= 82) {
      return [
        const Color(0xFF0D47A1),
        const Color(0xFF1976D2),
        const Color(0xFF1E88E5),
      ];
    }
    return [
      const Color(0xFF4A148C),
      const Color(0xFF6A1B9A),
      const Color(0xFFAB47BC),
    ];
  }

  static String getDayOfWeek(int weekday) {
    switch (weekday) {
      case 1:
        return 'Thứ 2';
      case 2:
        return 'Thứ 3';
      case 3:
        return 'Thứ 4';
      case 4:
        return 'Thứ 5';
      case 5:
        return 'Thứ 6';
      case 6:
        return 'Thứ 7';
      case 7:
        return 'CN';
      default:
        return '';
    }
  }

  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}';
  }

  static String formatTime(String isoTime) {
    if (isoTime.contains('T')) {
      return isoTime.split('T')[1];
    }
    return isoTime;
  }
}