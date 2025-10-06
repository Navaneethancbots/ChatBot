import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPre {

  Future<void> saveColor({required Color value, required String key}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(key, value.value);
  }

  Future<Color> loadColor(name) async {
    final prefs = await SharedPreferences.getInstance();
    int? colorValue = prefs.getInt(name);
    return colorValue != null ? Color(colorValue) : Colors.blue; // default color
  }


}