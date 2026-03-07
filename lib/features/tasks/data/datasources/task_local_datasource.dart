import 'dart:convert';

import 'package:hive_ce/hive.dart';

import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getCachedTasks();
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<void> cacheTask(TaskModel task);
  Future<void> removeTask(String id);
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  static const String _boxName = 'tasks_cache';

  Future<Box<String>> get _box async => await Hive.openBox<String>(_boxName);

  @override
  Future<List<TaskModel>> getCachedTasks() async {
    final box = await _box;
    return box.values
        .map((s) => TaskModel.fromJson(json.decode(s)))
        .toList();
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    final box = await _box;
    await box.clear();
    for (final task in tasks) {
      await box.put(task.id, json.encode(task.toJson()));
    }
  }

  @override
  Future<void> cacheTask(TaskModel task) async {
    final box = await _box;
    await box.put(task.id, json.encode(task.toJson()));
  }

  @override
  Future<void> removeTask(String id) async {
    final box = await _box;
    await box.delete(id);
  }
}