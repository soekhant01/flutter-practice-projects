import 'package:flutter/cupertino.dart';

class Product {
  final GlobalKey key;
  final String name;
  final String price;
  final IconData icon;

  Product(
      {required this.key,
        required this.name,
        required this.price,
        required this.icon});
}
