import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habbit_tracker/services/hive_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);

  final String root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;
}

bool _hiveTestReady = false;

Future<void> initHiveForTests() async {
  if (_hiveTestReady) return;
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = await Directory.systemTemp.createTemp('habbit_tracker_test_');
  PathProviderPlatform.instance = _FakePathProvider(dir.path);
  await HiveService().init();
  _hiveTestReady = true;
}

Future<void> resetHive() => HiveService().clear();