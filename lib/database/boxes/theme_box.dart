import 'package:hive_flutter/hive_flutter.dart';

class ThemeBox {
  static Box get box => Hive.box('theme');
}