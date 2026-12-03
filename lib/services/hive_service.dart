import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:habbit_tracker/core/core.dart';
import 'package:habbit_tracker/data/local/hive_adapters.dart';

class HiveService {
  static final HiveService _instance = HiveService._internal();
  factory HiveService() => _instance;
  HiveService._internal();

  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    registerHiveAdapters();
    _box = await Hive.openBox(StoreConstants.habbitAppBox);
  }

  Future<void> put(String key, dynamic value) async {
    await _box.put(key, value);
  }

  T? get<T>(String key, {T? defaultValue}) {
    return _box.get(key, defaultValue: defaultValue) as T?;
  }

  Future<void> delete(String key) async {
    await _box.delete(key);
  }

  Future<void> clear() async {
    await _box.clear();
  }

  ValueListenable<Box<dynamic>> getListenable(String key) {
    return _box.listenable(keys: [key]);
  }
}
