import 'package:flutter/material.dart';
import 'product.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product p;
  final bool isFav;
  final VoidCallback onFav;

  ProductDetailScreen({required this.p, required this.isFav, required this.onFav});

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  bool _isFav = false;
  @override
  void initState() {
    super.initState();
    _isFav = widget.isFav;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Товар'),
        actions: [
          IconButton(
            icon: Icon(_isFav ? Icons.star : Icons.star_border, color: _isFav ? Colors.amber : null),
            onPressed: () {
              setState(() {
                _isFav = !_isFav;
              });
              widget.onFav();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.network(widget.p.img, fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Center(child: Icon(Icons.image, size: 60))),
            ),
            SizedBox(height: 16),
            Text(widget.p.title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(widget.p.cat, style: TextStyle(color: Colors.blue.shade900)),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Text('${widget.p.price.toStringAsFixed(2)}\$', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                Spacer(),
                Row(children: [
                  Icon(Icons.star, color: Colors.amber),
                  SizedBox(width: 4),
                  Text('${widget.p.rate.toStringAsFixed(1)}', style: TextStyle(fontSize: 18)),
                ]),
              ],
            ),
            SizedBox(height: 16),
            Divider(),
            SizedBox(height: 16),
            Text('Описание:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text(widget.p.desc, style: TextStyle(fontSize: 15, height: 1.4)),
          ],
        ),
      ),
    );
  }
}