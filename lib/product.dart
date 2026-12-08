class Product {
  int id;
  String title;
  double price;
  String desc;
  String cat;
  String img;
  double rate;
  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.desc,
    required this.cat,
    required this.img,
    required this.rate,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    return Product(
      id: j['id'],
      title: j['title'],
      price: (j['price'] as num).toDouble(),
      desc: j['description'],
      cat: j['category'],
      img: j['image'],
      rate: (j['rating']['rate'] as num).toDouble(),
    );
  }
}