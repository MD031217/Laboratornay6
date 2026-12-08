import 'dart:convert';
import 'package:http/http.dart' as http;
import 'product.dart';

class Api {
  static const String url = 'https://fakestoreapi.com';
  static Future<List<Product>> getProducts() async {
    var res = await http.get(Uri.parse('$url/products'));
    if (res.statusCode == 200) {
      var list = jsonDecode(res.body) as List;
      return list.map((j) => Product.fromJson(j)).toList();
    }
    throw Exception('Ошибка сети: ${res.statusCode}');
  }
  static Future<List<String>> getCategories() async {
    var res = await http.get(Uri.parse('$url/products/categories'));
    if (res.statusCode == 200) {
      var list = jsonDecode(res.body) as List;
      return list.map((e) => e.toString()).toList();
    }
    return [];
  }
  static Future<List<Product>> getByCategory(String cat) async {
    var res = await http.get(Uri.parse('$url/products/category/$cat'));
    if (res.statusCode == 200) {
      var list = jsonDecode(res.body) as List;
      return list.map((j) => Product.fromJson(j)).toList();
    }
    return [];
  }
}