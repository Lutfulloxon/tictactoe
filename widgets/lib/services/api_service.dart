import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../models/widget_info.dart';
import '../data/widgets_data.dart';

class ApiService {
  static const String baseUrl = 'https://api.flutter-widgets.com'; // Misol URL

  // Widget ro'yxatini API dan olish
  static Future<List<WidgetInfo>> fetchWidgets() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/widgets'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => WidgetInfo.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load widgets: ${response.statusCode}');
      }
    } catch (e) {
      print('API Error: $e');
      // Fallback: lokal ma'lumotlarni qaytarish
      return _getLocalWidgets();
    }
  }

  // Bitta widgetni ID bo'yicha olish
  static Future<WidgetInfo?> fetchWidgetById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/widgets/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return WidgetInfo.fromJson(data);
      } else {
        return null;
      }
    } catch (e) {
      print('API Error: $e');
      return null;
    }
  }

  // Widget qidirish
  static Future<List<WidgetInfo>> searchWidgets(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/widgets/search?q=$query'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => WidgetInfo.fromJson(json)).toList();
      } else {
        throw Exception('Search failed: ${response.statusCode}');
      }
    } catch (e) {
      print('Search API Error: $e');
      return [];
    }
  }

  // Internet ulanishini tekshirish
  static Future<bool> checkInternetConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('https://www.google.com'),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Lokal ma'lumotlar (fallback)
  static List<WidgetInfo> _getLocalWidgets() {
    return widgetsData;
  }
}
