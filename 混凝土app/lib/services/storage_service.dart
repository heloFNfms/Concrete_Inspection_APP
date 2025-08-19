import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 简单的本地存储服务，替代shared_preferences
/// 使用内存存储 + 可选文件持久化
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  // 内存存储
  final Map<String, dynamic> _memoryStorage = {};

  // 文件存储路径
  String? _storagePath;
  bool _initialized = false;

  /// 初始化存储服务
  Future<void> init() async {
    if (_initialized) return;

    try {
      // 获取应用文档目录
      final directory = await getApplicationDocumentsDirectory();
      _storagePath = '${directory.path}/app_storage.json';

      // 尝试从文件加载数据
      await _loadFromFile();
      _initialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('存储服务初始化失败: $e');
      }
      _initialized = true; // 即使失败也标记为已初始化，使用内存存储
    }
  }

  /// 从文件加载数据到内存
  Future<void> _loadFromFile() async {
    if (_storagePath == null) return;

    try {
      final file = File(_storagePath!);
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = jsonDecode(content) as Map<String, dynamic>;
        _memoryStorage.addAll(data);
      }
    } catch (e) {
      if (kDebugMode) {
        print('从文件加载数据失败: $e');
      }
    }
  }

  /// 保存数据到文件
  Future<void> _saveToFile() async {
    if (_storagePath == null) return;

    try {
      final file = File(_storagePath!);
      await file.writeAsString(jsonEncode(_memoryStorage));
    } catch (e) {
      if (kDebugMode) {
        print('保存数据到文件失败: $e');
      }
    }
  }

  /// 存储字符串
  Future<bool> setString(String key, String value) async {
    await init();
    _memoryStorage[key] = value;
    await _saveToFile();
    return true;
  }

  /// 获取字符串
  Future<String?> getString(String key) async {
    await init();
    return _memoryStorage[key] as String?;
  }

  /// 存储布尔值
  Future<bool> setBool(String key, bool value) async {
    await init();
    _memoryStorage[key] = value;
    await _saveToFile();
    return true;
  }

  /// 获取布尔值
  Future<bool?> getBool(String key) async {
    await init();
    return _memoryStorage[key] as bool?;
  }

  /// 存储整数
  Future<bool> setInt(String key, int value) async {
    await init();
    _memoryStorage[key] = value;
    await _saveToFile();
    return true;
  }

  /// 获取整数
  Future<int?> getInt(String key) async {
    await init();
    return _memoryStorage[key] as int?;
  }

  /// 存储双精度浮点数
  Future<bool> setDouble(String key, double value) async {
    await init();
    _memoryStorage[key] = value;
    await _saveToFile();
    return true;
  }

  /// 获取双精度浮点数
  Future<double?> getDouble(String key) async {
    await init();
    return _memoryStorage[key] as double?;
  }

  /// 存储字符串列表
  Future<bool> setStringList(String key, List<String> value) async {
    await init();
    _memoryStorage[key] = value;
    await _saveToFile();
    return true;
  }

  /// 获取字符串列表
  Future<List<String>?> getStringList(String key) async {
    await init();
    final value = _memoryStorage[key];
    if (value is List) {
      return value.cast<String>();
    }
    return null;
  }

  /// 删除指定键的数据
  Future<bool> remove(String key) async {
    await init();
    _memoryStorage.remove(key);
    await _saveToFile();
    return true;
  }

  /// 清空所有数据
  Future<bool> clear() async {
    await init();
    _memoryStorage.clear();
    await _saveToFile();
    return true;
  }

  /// 检查是否包含指定键
  Future<bool> containsKey(String key) async {
    await init();
    return _memoryStorage.containsKey(key);
  }

  /// 获取所有键
  Future<Set<String>> getKeys() async {
    await init();
    return _memoryStorage.keys.toSet();
  }

  /// 同步方法 - 仅使用内存存储，不持久化
  /// 适用于临时数据或性能敏感场景

  String? getStringSync(String key) {
    return _memoryStorage[key] as String?;
  }

  void setStringSync(String key, String value) {
    _memoryStorage[key] = value;
  }

  bool? getBoolSync(String key) {
    return _memoryStorage[key] as bool?;
  }

  void setBoolSync(String key, bool value) {
    _memoryStorage[key] = value;
  }

  int? getIntSync(String key) {
    return _memoryStorage[key] as int?;
  }

  void setIntSync(String key, int value) {
    _memoryStorage[key] = value;
  }

  void removeSync(String key) {
    _memoryStorage.remove(key);
  }

  bool containsKeySync(String key) {
    return _memoryStorage.containsKey(key);
  }
}
