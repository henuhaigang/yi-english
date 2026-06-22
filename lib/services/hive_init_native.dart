import 'dart:io';
import 'package:hive/hive.dart';

Future<void> initHive() async {
  // On iOS, use NSHome directory
  final home = Platform.environment['HOME'] ?? '/tmp';
  final hiveDir = Directory('$home/Documents/hive_data');
  if (!hiveDir.existsSync()) hiveDir.createSync(recursive: true);
  Hive.init(hiveDir.path);
}
