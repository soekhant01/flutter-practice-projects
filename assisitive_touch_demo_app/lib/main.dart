import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Loaded before runApp so the button is drawn at its saved position on the
  // very first frame (no jump from a default position).
  final prefs = await SharedPreferences.getInstance();
  runApp(StockMApp(prefs: prefs));
}
