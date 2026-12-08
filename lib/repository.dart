import 'product.dart';
import 'api_client.dart';

class Repo {
  static Future<List<Product>> loadAll() {
    return Api.getProducts();
  }
  static Future<List<Product>> loadByCat(String cat) {
    return Api.getByCategory(cat);
  }
  static Future<List<String>> loadCats() {
    return Api.getCategories();
  }
}