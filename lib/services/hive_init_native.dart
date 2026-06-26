import 'dart:io';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

Future<void> initHive() async {
  final dir = await getApplicationDocumentsDirectory();
  final hiveDir = Directory('${dir.path}/hive_data');
  if (!hiveDir.existsSync()) hiveDir.createSync(recursive: true);
  Hive.init(hiveDir.path);
}
