import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Storage {
  static const String key = 'fav';
  static Future<void> saveFav(List<int> ids) async {
    var prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(ids));
  }
  static Future<List<int>> loadFav() async {
    var prefs = await SharedPreferences.getInstance();
    var s = prefs.getString(key);
    if (s == null) return [];
    var list = jsonDecode(s) as List;
    return list.map((e) => e as int).toList();
  }
}