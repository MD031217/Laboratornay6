import 'package:flutter/material.dart';
import 'product.dart';
import 'repository.dart';
import 'storage.dart';
import 'product_detail_screen.dart';

enum St { idle, load, ok, err, empty }

class ProductListScreen extends StatefulWidget {
  @override
  _ProductListScreenState createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Product> all = [];
  List<Product> show = [];
  List<String> cats = [];
  St st = St.idle;
  String err = '';
  String q = '';
  String? selCat;
  String sort = 'name';
  List<int> fav = [];
  bool showFavOnly = false;
  double minPrice = 0;
  double maxPrice = 1000;
  double globalMinPrice = 0;
  double globalMaxPrice = 1000;
  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() async {
    setState(() => st = St.load);
    try {
      var c = await Repo.loadCats();
      var p = await Repo.loadAll();
      var f = await Storage.loadFav();
      if (p.isNotEmpty) {
        globalMinPrice = p.map((e) => e.price).reduce((a, b) => a < b ? a : b);
        globalMaxPrice = p.map((e) => e.price).reduce((a, b) => a > b ? a : b);
        minPrice = globalMinPrice;
        maxPrice = globalMaxPrice;
      }
      
      setState(() {
        cats = c;
        all = p;
        fav = f;
        _apply();
        st = St.ok;
      });
    } catch (e) {
      setState(() {
        err = e.toString().replaceFirst('Exception: ', '');
        st = St.err;
      });
    }
  }

  void _apply() {
    var tmp = List<Product>.from(all);
    if (selCat != null) {
      tmp = tmp.where((p) => p.cat == selCat).toList();
    }
    if (showFavOnly) {
      tmp = tmp.where((p) => fav.contains(p.id)).toList();
    }
    tmp = tmp.where((p) => p.price >= minPrice && p.price <= maxPrice).toList();
    if (q.isNotEmpty) {
      tmp = tmp.where((p) => p.title.toLowerCase().contains(q.toLowerCase())).toList();
    }
    if (sort == 'priceAsc') {
      tmp.sort((a, b) => a.price.compareTo(b.price));
    } else if (sort == 'priceDesc') {
      tmp.sort((a, b) => b.price.compareTo(a.price));
    } else {
      tmp.sort((a, b) => a.title.compareTo(b.title));
    }
    show = tmp;
  }

  void _toggleFav(int id) {
    setState(() {
      if (fav.contains(id)) {
        fav.remove(id);
      } else {
        fav.add(id);
      }
    });
    Storage.saveFav(fav);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Магазин')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Поиск...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (v) {
                setState(() {
                  q = v;
                  _apply();
                });
              },
            ),
          ),
          Container(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 8),
              children: [
                _catChip(null, 'Все'),
                ...cats.map((c) => _catChip(c, c)),
                Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber),
                        SizedBox(width: 4),
                        Text('Избранное'),
                      ],
                    ),
                    selected: showFavOnly,
                    onSelected: (_) {
                      setState(() {
                        showFavOnly = !showFavOnly;
                        _apply();
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey.shade100,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Цена:', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '${minPrice.toStringAsFixed(0)}\$ - ${maxPrice.toStringAsFixed(0)}\$',
                      style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text('${globalMinPrice.toStringAsFixed(0)}\$', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    Expanded(
                      child: RangeSlider(
                        min: globalMinPrice,
                        max: globalMaxPrice,
                        values: RangeValues(minPrice, maxPrice),
                        onChanged: (values) {
                          setState(() {
                            minPrice = values.start;
                            maxPrice = values.end;
                            _apply();
                          });
                        },
                        divisions: 20,
                        labels: RangeLabels(
                          '${minPrice.toStringAsFixed(0)}\$',
                          '${maxPrice.toStringAsFixed(0)}\$',
                        ),
                      ),
                    ),
                    Text('${globalMaxPrice.toStringAsFixed(0)}\$', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Text('Сортировка: ', style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButton<String>(
                  value: sort,
                  items: [
                    DropdownMenuItem(value: 'name', child: Text('По имени')),
                    DropdownMenuItem(value: 'priceAsc', child: Text('Цена ↑')),
                    DropdownMenuItem(value: 'priceDesc', child: Text('Цена ↓')),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        sort = v;
                        _apply();
                      });
                    }
                  },
                ),
                Spacer(),
                Text('Найдено: ${show.length}', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Divider(height: 1),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _catChip(String? cat, String label) {
    var sel = selCat == cat;
    return Padding(
      padding: EdgeInsets.only(right: 6),
      child: FilterChip(
        label: Text(label),
        selected: sel,
        onSelected: (_) {
          setState(() {
            selCat = sel ? null : cat;
            _apply();
          });
        },
      ),
    );
  }

  Widget _buildBody() {
    if (st == St.load) {
      return Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Загрузка...')],
      ));
    }
    if (st == St.err) {
      return Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 60, color: Colors.red),
          SizedBox(height: 16),
          Padding(padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(err, textAlign: TextAlign.center)),
          SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _init,
            icon: Icon(Icons.refresh),
            label: Text('Повторить'),
          ),
        ],
      ));
    }
    if (st == St.empty || show.isEmpty) {
      return Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Icon(Icons.search_off, size: 60, color: Colors.grey),
          SizedBox(height: 16), Text('Ничего не найдено', style: TextStyle(color: Colors.grey))],
      ));
    }
    return GridView.builder(
      padding: EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: show.length,
      itemBuilder: (ctx, i) {
        var p = show[i];
        var isFav = fav.contains(p.id);
        return Stack(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(
                    p: p,
                    isFav: fav.contains(p.id),
                    onFav: () => _toggleFav(p.id),
                  ),
                ));
              },
              child: Card(
                elevation: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(8),
                        child: Image.network(p.img, fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Icon(Icons.image, size: 40)),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${p.price.toStringAsFixed(2)}\$',
                                style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                              Row(children: [
                                Icon(Icons.star, size: 14, color: Colors.amber),
                                Text(p.rate.toStringAsFixed(1), style: TextStyle(fontSize: 12)),
                              ]),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _toggleFav(p.id);
                },
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFav ? Icons.star : Icons.star_border,
                    color: isFav ? Colors.amber : Colors.grey,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}