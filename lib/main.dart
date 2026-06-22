import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'app.dart';
import 'services/hive_init.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHive();
  await Hive.openBox<String>('progress');
  runApp(const ProviderScope(child: YiEnglishApp()));
}
